#!/bin/bash
# library.sh
# Cyclone version , written for Scheme+ for Cyclone
#
# library.sh name "imports" file ... : writes on the standard output the library (scheme-plus name) made of the files , that exports
# all the variables they define
# library.sh --names file ... : the forms that register these variables for the evaluator (expander/evaluator.scm) : x:register! with
# the value , or x:register-variable! when the variable is assigned by the code ; and x:inline! with the forms define-c

# Copyright 2026 Damien MATTEI

# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.

# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.

# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.


names() { sed -n 's/^(define-c \([^ ]*\).*/\1/p; s/^(define (\([^ )]*\).*/\1/p; s/^(define \([^( ][^ ]*\).*/\1/p' "$@" | sort -u; }

if [ "$1" = --names ]; then
  shift
  names "$@" | while read -r name; do
    if grep -q -F "(set! $name " "$@"; then echo "(x:register-variable! '$name (lambda () $name))"; else echo "(x:register! '$name $name)"; fi
  done
  # the procedures written in C (a form ends at the first line that ends with ")
  sed -n '/^(define-c /,/")$/p' "$@" | sed "s/^(define-c /(x:inline! '(define-c /; s/\")\$/\"))/"
else
  name=$1; imports=$2; shift 2
  echo ";; lib/scheme-plus/$name.sld : made by make , from $* ; do not edit"
  echo
  echo "(define-library (scheme-plus $name)"
  echo "(import (scheme base) (scheme char) (scheme complex) (scheme cxr) (scheme inexact) (scheme file) (scheme process-context) (scheme time) (scheme write)$imports)"
  echo "(export"
  names "$@"
  echo ")"
  echo "(begin"
  cat "$@"
  echo "))"
fi
