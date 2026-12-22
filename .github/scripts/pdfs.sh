#!/usr/bin/env bash
# `plan` lists the documents without a cached PDF. `collect` puts all PDFs into dist/ and the new ones into changed/.
set -euo pipefail

cache=pdfcache
# A change of the build itself rebuilds everything.
salt="$(cat .github/workflows/build.yml .github/scripts/pdfs.sh | sha256sum)"

documents() {
  grep -rl --include='*.tex' '^\\documentclass' . | sed 's#^\./##' | sort
}

# The documents of a lecture share figures, so they depend on all files of that lecture.
fingerprint() {
  local course kind topic rest
  IFS=/ read -r course kind topic rest <<< "$1"
  { echo "$salt $1"; git ls-files -s -- ":(glob)$course/*/$topic/**"; } | sha256sum | cut -d' ' -f1
}

target() {
  local course kind topic rest
  IFS=/ read -r course kind topic rest <<< "$1"
  echo "${course}__${kind}__${topic}.pdf"
}

check() {
  local file course kind topic rest foreign
  for file in $(documents); do
    IFS=/ read -r course kind topic rest <<< "$file"
    if [[ ! "$kind/$rest" =~ ^(Skripte/skript|Lernskripte/lernskript|Lernzettel/lernzettel)\.tex$ ]]; then
      echo "Unexpected location: $file (expected <Course>/Skripte/<Topic>/skript.tex, <Course>/Lernskripte/<Topic>/lernskript.tex or <Course>/Lernzettel/<Topic>/lernzettel.tex)" >&2
      exit 1
    fi
    foreign="$(grep -rhoE --include='*.tex' '\.\./\.\./(\.\./|[A-Za-z]+/[^/}]+)' "$course/$kind/$topic" |
      grep -vxE "\.\./\.\./(Skripte|Lernskripte|Lernzettel)/$topic" || true)"
    if [[ -n "$foreign" ]]; then
      echo "$course/$kind/$topic uses files of another lecture, which would not trigger a rebuild: $foreign" >&2
      exit 1
    fi
  done
}

plan() {
  check
  if [[ "${REBUILD:-}" == true ]]; then rm -rf "$cache"; fi
  local file files=""
  for file in $(documents); do
    [[ -f "$cache/$(fingerprint "$file").pdf" ]] || files+="$file"$'\n'
  done
  printf 'files<<EOF\n%sEOF\n' "$files" >> "${GITHUB_OUTPUT:-/dev/null}"
  printf 'To build:\n%s' "$files"
}

collect() {
  rm -rf dist changed
  mkdir -p dist changed "$cache"
  local file hash pdf
  local -A used=()
  for file in $(documents); do
    hash="$(fingerprint "$file")"
    pdf="$cache/$hash.pdf"
    used[$pdf]=1
    if [[ ! -f "$pdf" ]]; then
      cp "${file%.tex}.pdf" "$pdf"
      cp "$pdf" "changed/$(target "$file")"
    fi
    cp "$pdf" "dist/$(target "$file")"
  done
  # Without this an undone change would be found in the cache and never be uploaded again.
  for pdf in "$cache"/*.pdf; do
    [[ -n "${used[$pdf]:-}" ]] || rm "$pdf"
  done
  echo "$(ls dist | wc -l) PDFs, $(ls changed | wc -l) new"
}

"$1"
