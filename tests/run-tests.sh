#!/bin/bash
# the tests of Scheme+ for Cyclone : each file name+.scm is converted (curly-infix2prefix4cyclone , or sweet-infix2prefix4cyclone for a
# name that ends with -sweet) , compiled by cyclone+ in a temporary directory , and run
# usage : tests/run-tests.sh [name ...] (without +.scm ; JOBS files at the same time , 4)
export R=$(cd "$(dirname "$0")/.." && pwd)
export T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
cp "$R/tests/cyclone-differences.scm" "$T/" # the known differences of Cyclone , counted apart
one() {
  n=$1; cd "$T" || exit 1
  case $n in *-sweet) parser=sweet-infix2prefix4cyclone ;; *) parser=curly-infix2prefix4cyclone ;; esac
  # the library (tests rackunit) is found by -I
  "$R/$parser" -I "$R" "$R/tests/$n+.scm" > "$n.scm" 2> "$n.err" || { echo "$n : the conversion failed"; tail -5 "$n.err"; return 1; }
  "$R/cyclone+" "$n.scm" -COPT -O1 2> "$n.err" || { echo "$n : the compilation failed"; head -5 "$n.err"; return 1; }
  timeout 300 "./$n" < /dev/null > "$n.out" 2>&1
  e=$?; cat "$n.out"; grep -q ' checks passed , 0 failed' "$n.out" && [ $e = 0 ]
}
export -f one
names="$*"; [ -z "$names" ] && names=$(cd "$R/tests" && ls *+.scm | sed 's/+\.scm$//')
printf '%s\n' $names | xargs -P "${JOBS:-4}" -I{} bash -c 'o=$(one "$1"); s=$?; printf "%s\n" "$o"; exit $s' _ {}
[ $? = 0 ]
