#!/usr/bin/env bash
# Regression tests for pdfs.sh with placeholder PDFs and a stand-in for Nextcloud.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
script="${SCRIPT:-$root/.github/scripts/pdfs.sh}"
tmp="$(mktemp -d)"
export REMOTE="$tmp/remote" NEXTCLOUD_URL=http://nc NEXTCLOUD_USER=user NEXTCLOUD_APP_PASSWORD=secret
failed=0

mkdir -p "$tmp/bin" "$REMOTE" "$tmp/repo/.github/scripts" "$tmp/repo/.github/workflows"
cat > "$tmp/bin/curl" <<'CURL'
#!/usr/bin/env bash
args=("$@")
url="${args[-1]}"
path="$REMOTE/${url#*/Skripte/}"
for ((i = 0; i < ${#args[@]}; i++)); do
  case "${args[i]}" in
    MKCOL) exit 0 ;;
    --upload-file)
      [[ -n "${FAIL:-}" && "$url" == *$FAIL* ]] && exit 22
      # Once a PDF has arrived, writing the record fails.
      if [[ -n "${FAIL_RECORD:-}" ]]; then
        [[ "$url" == *upload-stand* && -e "$FAIL_RECORD" ]] && exit 22
        [[ "$url" == *.pdf ]] && touch "$FAIL_RECORD"
      fi
      mkdir -p "$(dirname "$path")" && cp "${args[i + 1]}" "$path"
      exit
      ;;
    --output)
      [[ -f "$path" ]] || exit 22
      cp "$path" "${args[i + 1]}"
      exit
      ;;
  esac
done
CURL
chmod +x "$tmp/bin/curl"
export PATH="$tmp/bin:$PATH"

cd "$tmp/repo"
git init -q .
cp "$script" .github/scripts/pdfs.sh
cp "$root/.github/workflows/build.yml" .github/workflows/
cp "$root/.gitignore" .
for lecture in A/Skripte/t1 A/Lernzettel/t1 A/Skripte/t2 B/Skripte/t3; do
  kind="${lecture#*/}"
  case "${kind%/*}" in Skripte) name=skript ;; *) name=lernzettel ;; esac
  mkdir -p "$lecture"
  printf '%s\n' '\documentclass{article}' "% $lecture" > "$lecture/$name.tex"
done
mkdir gemeinsam
echo one > gemeinsam/praeambel.tex
echo one > A/kurs.sty
git add -A

expect() {
  if [[ "$2" == "$3" ]]; then
    echo "ok   $1"
  else
    echo "FAIL $1: got '$2', expected '$3'"
    failed=1
  fi
}
planned() {
  bash .github/scripts/pdfs.sh plan 2>&1 | grep -c '\.tex$' || true
}
# Stands in for LaTeX: the PDF holds the source, so its version can be checked.
build() {
  local file
  GITHUB_OUTPUT="$tmp/out" bash .github/scripts/pdfs.sh plan > /dev/null
  for file in $(sed -n '/\.tex$/p' <(sed '1d;$d' "$tmp/out")); do cat "$file" > "${file%.tex}.pdf"; done
  : > "$tmp/out"
  bash .github/scripts/pdfs.sh collect > /dev/null
}
publish() {
  bash .github/scripts/pdfs.sh upload
}
sent() {
  publish | grep -c '^Uploaded' || true
}
there() {
  tail -n1 "$REMOTE/A/${1:-Skripte}/t1.pdf"
}

expect "empty cache builds everything" "$(planned)" 4
build
expect "first upload sends everything" "$(sent)" 4
expect "nothing changed, nothing built" "$(planned)" 0
expect "nothing changed, nothing sent" "$(sent)" 0

cp -r pdfcache "$tmp/oldcache"
echo '% new' >> A/Skripte/t1/skript.tex
expect "unstaged change rebuilds its lecture" "$(planned)" 2
build
expect "changed lecture is sent" "$(sent)" 2
git checkout -q A/Skripte/t1/skript.tex
rm -r pdfcache
cp -r "$tmp/oldcache" pdfcache
expect "older cache builds nothing" "$(planned)" 0
build
expect "older cache still corrects Nextcloud" "$(sent)" 2
expect "Nextcloud has the current version" "$(there)" "% A/Skripte/t1"

echo '% broken upload' >> A/Skripte/t1/skript.tex
build
expect "failing upload fails the run" "$(FAIL=Skripte/t1.pdf publish > /dev/null 2>&1 && echo ok || echo failed)" failed
expect "after a failed upload nothing is rebuilt" "$(planned)" 0
build
publish > /dev/null
expect "failed upload is repeated" "$(there)" "% broken upload"

echo '% halfway' >> A/Lernzettel/t1/lernzettel.tex
build
FAIL_RECORD="$tmp/record" publish > /dev/null 2>&1 || true
expect "PDF arrives although the record fails" "$(there Lernzettel)" "% halfway"
git checkout -q A/Lernzettel/t1/lernzettel.tex
build
publish > /dev/null
expect "undone change after a failed run is sent" "$(there Lernzettel)" "% A/Lernzettel/t1"

echo two > gemeinsam/praeambel.tex
expect "shared file rebuilds all documents" "$(planned)" 4
build
echo two > A/kurs.sty
expect "file of a course rebuilds only that course" "$(planned)" 3
build
echo new > A/Skripte/t2/neu.tex
expect "new untracked file counts" "$(planned)" 1
build
echo '\input{../../../gemeinsam/praeambel}' >> A/Skripte/t2/skript.tex
expect "shared file may be included" "$(planned)" 1
build
echo '% comment' >> .github/workflows/build.yml
expect "changed workflow rebuilds everything" "$(planned)" 4
build
expect "rebuild builds everything" "$(REBUILD=true planned)" 4
build
expect "rebuild sends everything" "$(REBUILD=true sent)" 4
echo '\input{../t1/skript}' >> A/Skripte/t2/skript.tex
expect "file of another lecture is rejected" "$(bash .github/scripts/pdfs.sh plan > /dev/null 2>&1 && echo ok || echo rejected)" rejected

exit $failed
