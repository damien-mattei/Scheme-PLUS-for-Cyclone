#!/bin/bash
# annotation.sh : a library and a program of Scheme+ annotated with types (tests/annotation) , converted , compiled and run ; the
# output is compared with the expected one
# usage : tests/annotation.sh (make must have been run before)
D=$(cd "$(dirname "$0")" && pwd); R=$(dirname "$D")
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT; cd "$T" || exit 1; mkdir -p my
"$R/curly-infix2prefix4cyclone" "$D/annotation/lib+.sld" > my/lib.sld && "$R/curly-infix2prefix4cyclone" -I "$PWD" "$D/annotation/prog+.scm" > prog.scm || exit 1
"$R/cyclone+" prog.scm -COPT -O1 2> err || { echo "annotation : the compilation failed"; head -12 err; exit 1; }
timeout 100 ./prog < /dev/null > out 2>&1
if diff "$D/annotation/expected.txt" out > d; then echo "annotation : ok"; else echo "annotation : FAILED"; head -12 d; exit 1; fi
