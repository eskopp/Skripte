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
upload="" output=""
for ((i = 0; i < ${#args[@]}; i++)); do
  case "${args[i]}" in
    MKCOL) exit 0 ;;
    --upload-file) upload="${args[i + 1]}" ;;
    --output) output="${args[i + 1]}" ;;
  esac
done
reply() {
  printf '%s' "$1"
  exit 0
}
if [[ -n "$upload" ]]; then
  [[ -n "${FAIL:-}" && "$url" == *$FAIL* ]] && reply 500
  [[ -n "${REDIRECT:-}" && "$url" == *$REDIRECT* ]] && reply 302
  # Once a PDF has arrived, writing the record fails.
  if [[ -n "${FAIL_RECORD:-}" ]]; then
    [[ "$url" == *upload-stand* && -e "$FAIL_RECORD" ]] && reply 500
    [[ "$url" == *.pdf ]] && touch "$FAIL_RECORD"
  fi
  mkdir -p "$(dirname "$path")" && cp "$upload" "$path"
  reply 201
fi
[[ -f "$path" ]] || reply 404
cp "$path" "$output"
reply 200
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
  local out
  out="$(bash .github/scripts/pdfs.sh plan 2>&1)" || { echo error; return; }
  grep -c '\.tex$' <<< "$out" || true
}
# Stands in for LaTeX: the PDF holds the source, so its version can be checked. A line
# "% reads <path>" in a source stands for a file that LaTeX reads.
build() {
  local file
  GITHUB_OUTPUT="$tmp/out" bash .github/scripts/pdfs.sh plan > /dev/null
  for file in $(sed -n '/\.tex$/p' <(sed '1d;$d' "$tmp/out")); do
    cat "$file" > "${file%.tex}.pdf"
    {
      echo "PWD /container/${file%/*}"
      echo "INPUT /usr/share/texmf-dist/tex/latex/base/article.cls"
      echo "INPUT ${file##*/}"
      sed -n 's/^% reads /INPUT /p' "$file"
    } > "${file%.tex}.fls"
    [[ -z "${NO_FLS:-}" ]] || rm "${file%.tex}.fls"
    [[ -z "${EMPTY_FLS:-}" ]] || : > "${file%.tex}.fls"
  done
  : > "$tmp/out"
  bash .github/scripts/pdfs.sh collect > /dev/null
}
publish() {
  bash .github/scripts/pdfs.sh upload
}
sent() {
  local out
  out="$(publish)" || { echo error; return; }
  grep -c '^Uploaded' <<< "$out" || true
}
succeeds() {
  if "$@" > /dev/null 2>&1; then echo ok; else echo failed; fi
}
# Builds a document that reads the given file, in its own shell because a rejected build exits.
reading() {
  local file=A/Skripte/t2/skript.tex status=0
  cp "$file" "$tmp/source"
  echo "% reads $1" >> "$file"
  (build) > /dev/null 2>&1 &
  wait $! || status=$?
  cp "$tmp/source" "$file"
  if [[ $status == 0 ]]; then echo ok; else echo failed; fi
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
expect "failing upload fails the run" "$(FAIL=Skripte/t1.pdf succeeds publish)" failed
expect "after a failed upload nothing is rebuilt" "$(planned)" 0
build
publish > /dev/null
expect "failed upload is repeated" "$(there)" "% broken upload"

echo '% halfway' >> A/Lernzettel/t1/lernzettel.tex
build
expect "failing record fails the run" "$(FAIL_RECORD="$tmp/record" succeeds publish)" failed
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
echo '% redirected' >> A/Skripte/t1/skript.tex
build
expect "redirected upload fails the run" "$(REDIRECT=Skripte/t1.pdf succeeds publish)" failed
publish > /dev/null
expect "redirected upload is repeated" "$(there)" "% redirected"

mkdir -p B/gemeinsam
echo one > B/gemeinsam/praeambel.tex
echo png > A/Skripte/t1/bild.png
build
echo '% one' >> A/Skripte/t2/skript.tex
expect "reading a shared file is accepted" "$(reading ../../../gemeinsam/praeambel.tex)" ok
echo '% two' >> A/Skripte/t2/skript.tex
expect "reading a file of the own course is accepted" "$(reading /container/A/kurs.sty)" ok
echo '% three' >> A/Skripte/t2/skript.tex
expect "reading a file of another course is rejected" "$(reading ../../../B/gemeinsam/praeambel.tex)" failed
expect "reading a file of another lecture is rejected" "$(reading ../t1/bild.png)" failed
expect "its absolute path is rejected too" "$(reading /container/A/Skripte/t1/bild.png)" failed
expect "a rejected build leaves no PDF behind" "$(planned)" 1
expect "a build without the file list is rejected" "$(NO_FLS=1 reading skript.aux)" failed
expect "a build with an empty file list is rejected" "$(EMPTY_FLS=1 reading skript.aux)" failed
expect "a lecture name deeper in another lecture is rejected" "$(reading ../t1/kapitel/t2/inhalt.tex)" failed

git init -q --bare "$tmp/origin.git"
git remote add origin "$tmp/origin.git"
git -c user.name=test -c user.email=test@invalid -c commit.gpgsign=false commit -qm one
git push -q origin HEAD:main
newest() {
  GITHUB_SHA="$1" GITHUB_OUTPUT="$tmp/current" bash .github/scripts/pdfs.sh current > /dev/null
  cat "$tmp/current" 2> /dev/null || true
  rm -f "$tmp/current"
}
expect "the newest run of main publishes" "$(newest "$(git rev-parse HEAD)")" current=true
expect "an older run of main publishes nothing" "$(newest 0000000000000000000000000000000000000000)" ""

exit $failed
