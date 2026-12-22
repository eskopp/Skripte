#!/usr/bin/env bash
# plan: lists the documents without a cached PDF. collect: puts all PDFs into dist/.
# upload: sends the PDFs that Nextcloud does not have in this version.
set -euo pipefail

cache=pdfcache
# Fingerprints are taken before the build, so files written by LaTeX cannot change them.
plan_file=pdfplan

documents() {
  grep -rl --include='*.tex' --exclude-dir=node_modules '^\\documentclass' . | sed 's#^\./##' | sort
}

target() {
  local course kind topic rest
  IFS=/ read -r course kind topic rest <<< "$1"
  echo "${course}__${kind}__${topic}.pdf"
}

# Content of the working tree, so uncommitted changes count as well.
hashes() {
  git ls-files -z -co --exclude-standard -- "$@" | sort -z | while IFS= read -r -d '' file; do
    if [[ -f "$file" ]]; then sha256sum "$file"; fi
  done
}

# Everything outside the lecture folders that a document of this course could include.
shared() {
  local other excludes=()
  for other in "${courses[@]}"; do
    [[ "$other" == "$1" ]] || excludes+=(":(exclude)$other")
  done
  hashes . "${excludes[@]}" \
    ':(exclude,glob)*/Skripte/*/**' ':(exclude,glob)*/Lernskripte/*/**' ':(exclude,glob)*/Lernzettel/*/**' \
    ':(exclude)web' ':(exclude).github' ':(exclude).gitignore' ':(exclude)LICENSE' ':(exclude,glob)**/*.md'
}

# The documents of a lecture share figures, so they depend on all files of that lecture.
# The second argument stands for the shared files of the course.
fingerprint() {
  local course kind topic rest
  IFS=/ read -r course kind topic rest <<< "$1"
  {
    # A change of the build itself, including the TeX Live image, rebuilds everything.
    cat .github/workflows/build.yml .github/scripts/pdfs.sh
    echo "$1"
    hashes ":(glob)$course/*/$topic/**"
    echo "$2"
  } | sha256sum | cut -d' ' -f1
}

check() {
  local file course kind topic rest path resolved
  for file in $(documents); do
    IFS=/ read -r course kind topic rest <<< "$file"
    if [[ ! "$kind/$rest" =~ ^(Skripte/skript|Lernskripte/lernskript|Lernzettel/lernzettel)\.tex$ ]]; then
      echo "Unexpected location: $file (expected <Course>/Skripte/<Topic>/skript.tex, <Course>/Lernskripte/<Topic>/lernskript.tex or <Course>/Lernzettel/<Topic>/lernzettel.tex)" >&2
      exit 1
    fi
    while read -r path; do
      resolved="$(realpath -m --relative-to=. "$course/$kind/$topic/$path")"
      if [[ "$resolved" =~ ^([^/]+)/(Skripte|Lernskripte|Lernzettel)/([^/]+)/ &&
        "${BASH_REMATCH[1]}/${BASH_REMATCH[3]}" != "$course/$topic" ]]; then
        echo "$file uses a file of another lecture, move it to a shared folder: $path" >&2
        exit 1
      fi
    done < <(grep -rhoE --include='*.tex' --include='*.sty' '[^{}=, ]*\.\./[^{}, ]*' "$course/$kind/$topic" || true)
  done
}

plan() {
  check
  if [[ "${REBUILD:-}" == true ]]; then rm -rf "$cache"; fi
  local file course hash files="" all courses
  local -A shared_of=()
  all="$(documents)"
  mapfile -t courses < <(cut -d/ -f1 <<< "$all" | sort -u)
  # Once per course, not per document.
  for course in "${courses[@]}"; do shared_of[$course]="$(shared "$course")"; done
  : > "$plan_file"
  for file in $all; do
    hash="$(fingerprint "$file" "${shared_of[${file%%/*}]}")"
    printf '%s\t%s\n' "$hash" "$file" >> "$plan_file"
    [[ -f "$cache/$hash.pdf" ]] || files+="$file"$'\n'
  done
  printf 'files<<EOF\n%sEOF\n' "$files" >> "${GITHUB_OUTPUT:-/dev/null}"
  printf 'To build:\n%s' "$files"
}

collect() {
  rm -rf dist
  mkdir -p dist "$cache"
  local file hash pdf
  local -A used=()
  while IFS=$'\t' read -r hash file; do
    pdf="$cache/$hash.pdf"
    [[ -f "$pdf" ]] || cp "${file%.tex}.pdf" "$pdf"
    cp "$pdf" "dist/$(target "$file")"
    used[$pdf]=1
  done < "$plan_file"
  for pdf in "$cache"/*.pdf; do
    [[ -n "${used[$pdf]:-}" ]] || rm "$pdf"
  done
  echo "$(ls dist | wc -l) PDFs"
}

dav() {
  curl --silent --show-error --retry 3 --retry-delay 5 --connect-timeout 20 --max-time 300 \
    --user "$NEXTCLOUD_USER:$NEXTCLOUD_APP_PASSWORD" "$@"
}

# What Nextcloud holds is recorded in Nextcloud itself, the build cache may be older or gone.
upload() {
  local base="$NEXTCLOUD_URL/remote.php/dav/files/$NEXTCLOUD_USER/Skripte"
  local work state hash file name course kind topic count=0
  local -A there=() version=()
  local pending=()
  work="$(mktemp -d)"
  state="$work/upload-stand.tsv"
  # MKCOL answers 405 when the folder exists; a real error shows up in the PUT
  dav -X MKCOL "$base/" > /dev/null 2>&1 || true
  if [[ "${REBUILD:-}" != true ]] && dav --fail --output "$state" "$base/upload-stand.tsv" 2> /dev/null; then
    while IFS=$'\t' read -r name hash; do there[$name]=$hash; done < "$state"
  fi
  : > "$state"
  while IFS=$'\t' read -r hash file; do
    name="$(target "$file")"
    if [[ "${there[$name]:-}" == "$hash" ]]; then
      printf '%s\t%s\n' "$name" "$hash" >> "$state"
    else
      pending+=("$name")
      version[$name]=$hash
    fi
  done < "$plan_file"
  if ((${#pending[@]} == 0)); then
    echo "Nextcloud is up to date"
    return
  fi
  # Forget the old versions first: if this run fails halfway, the next one sends them again.
  dav --fail --upload-file "$state" "$base/upload-stand.tsv"
  for name in "${pending[@]}"; do
    IFS=/ read -r course kind topic <<< "${name//__//}"
    topic="${topic%.pdf}"
    dav -X MKCOL "$base/$course/" > /dev/null 2>&1 || true
    dav -X MKCOL "$base/$course/$kind/" > /dev/null 2>&1 || true
    dav --fail --upload-file "dist/$name" "$base/$course/$kind/$topic.pdf"
    printf '%s\t%s\n' "$name" "${version[$name]}" >> "$state"
    dav --fail --upload-file "$state" "$base/upload-stand.tsv"
    echo "Uploaded $course/$kind/$topic.pdf"
    count=$((count + 1))
  done
  echo "$count uploaded"
}

"$1"
