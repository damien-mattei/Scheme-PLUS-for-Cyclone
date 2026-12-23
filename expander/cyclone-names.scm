;; cyclone-names.scm
;; Cyclone version , written for Scheme+ for Cyclone
;;
;; the names that Cyclone 0.36.0 defines : a variable of a program with one of these names is renamed (expander.scm) ; and the
;; procedures of R7RS that Cyclone has , for the evaluator (evaluator.scm)

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

(for-each (lambda (s) (r7:hash-table-set! x:cyclone-names s #t))
 '(%halt %import %set-import-dirs! * *defined-macros* + - ... / < <= = => > >= Cyc-add-exception-handler Cyc-add-feature! Cyc-bytevector-copy
Cyc-compilation-environment Cyc-current-exception-handler Cyc-cvar? Cyc-default-exception-handler Cyc-display Cyc-end-thread! Cyc-fast-apply
Cyc-fast-assoc Cyc-fast-char-eq Cyc-fast-char-gt Cyc-fast-char-gte Cyc-fast-char-lt Cyc-fast-char-lte Cyc-fast-div Cyc-fast-eq Cyc-fast-gt
Cyc-fast-gte Cyc-fast-list-1 Cyc-fast-list-2 Cyc-fast-list-3 Cyc-fast-list-4 Cyc-fast-lt Cyc-fast-lte Cyc-fast-member Cyc-fast-mul
Cyc-fast-plus Cyc-fast-sub Cyc-fast-vector-2 Cyc-fast-vector-3 Cyc-fast-vector-4 Cyc-fast-vector-5 Cyc-flush-output-port Cyc-for-each-loop-1
Cyc-for-each-loop-2 Cyc-foreign-code Cyc-foreign-value Cyc-get-cvar Cyc-global-vars Cyc-has-cycle? Cyc-if Cyc-installation-dir Cyc-macro?
Cyc-map-loop-1 Cyc-map-loop-2 Cyc-obj=? Cyc-opaque? Cyc-peek-char Cyc-read-char Cyc-read-line Cyc-remove-exception-handler Cyc-set-cvar!
Cyc-spawn-thread! Cyc-stderr Cyc-stdin Cyc-stdout Cyc-string->utf8 Cyc-unsafe-car Cyc-unsafe-cdr Cyc-utf8->string Cyc-version Cyc-write
Cyc-write-char _ abs acos and angle any append apply asin assert assoc assq assv atan begin bignum? binary-port? boolean=? boolean?
bytevector bytevector-append bytevector-copy bytevector-copy! bytevector-length bytevector-u8-ref bytevector-u8-set! bytevector? caaaaar
caaaar caaadr caaar caadar caaddr caadr caar cadaar cadadr cadar caddar cadddr caddr cadr call-with-current-continuation
call-with-input-file call-with-output-file call-with-port call-with-values call/cc car case case-lambda cdaaar cdaadr cdaar cdadar cdaddr
cdadr cdar cddaar cddadr cddar cdddar cddddr cdddr cddr cdr ceiling cell cell-get char->integer char-alphabetic? char-ci<=? char-ci<?
char-ci=? char-ci>=? char-ci>? char-downcase char-foldcase char-lower-case? char-numeric? char-ready? char-upcase char-upper-case?
char-whitespace? char<=? char<? char=? char>=? char>? char? close-input-port close-output-port close-port command-line
command-line-arguments complex? cond cond-expand cons cons-source cos create-environment current-error-port current-input-port current-jiffy
current-output-port current-second define define-c define-library define-record-type define-syntax define-values delay delay-force
delete-file denominator digit-value display do dynamic-wind else emergency-exit eof-object eof-object? eq? equal? eqv? er-macro-transformer
error error-object-irritants error-object-message error-object? error/loc eval eval-from-c even? every exact exact-integer-sqrt
exact-integer? exact? exit exp expand expand-lambda-body export expt fast-string<=? fast-string<? fast-string=? fast-string>=? fast-string>?
features file-exists? finite? floor floor-quotient floor-remainder floor/ flush-output-port foldl foldr for-each force gcd
get-environment-variable get-environment-variables get-macros get-output-bytevector get-output-string guard guard-aux if imag-part import
import-shared-object imported? include include-ci inexact inexact? infinite? inline input-port-open? input-port? integer->char integer?
is-a? jiffies-per-second lambda lcm length let let* let*-values let-syntax let-values letrec letrec* letrec-syntax list list->string
list->vector list-copy list-ref list-set! list-tail list? log macro:add! macro:cleanup macro:expand macro:get-defined-macros macro:get-env
macro:load-env! macro:macro? magnitude make-bytevector make-constructor make-constructor/args make-getter make-list make-parameter
make-polar make-promise make-record-marker make-rectangular make-setter make-string make-type-predicate make-vector map max member memq memv
min modulo nan? negative? newline not null? number->string number? numerator odd? open-binary-input-file open-binary-output-file
open-input-bytevector open-input-file open-input-string open-output-bytevector open-output-file open-output-string or output-port-open?
output-port? pair? parameterize peek-char peek-u8 port? positive? procedure? promise? quasiquote quote quotient raise raise-continuable
rational? rationalize read read-all read-all/source read-bytevector read-bytevector! read-char read-line read-string read-u8 real-part real?
receive record? register-simple-type remainder reverse round set! set-car! set-cdr! set-cell! set-global! set-global-unsafe!
setup-environment sin slot-ref slot-set! sqrt square string string->list string->number string->symbol string->utf8 string->vector
string-append string-ci<=? string-ci<? string-ci=? string-ci>=? string-ci>? string-cmp string-copy string-copy! string-downcase string-fill!
string-foldcase string-for-each string-length string-map string-ref string-set! string-upcase string<=? string<? string=? string>=? string>?
string? substring symbol->string symbol=? symbol? syntax-error syntax-rules system tan textual-port? truncate truncate-quotient
truncate-remainder truncate/ type-slot-offset unless unquote unquote-splicing utf8->string values vector vector->list vector->string
vector-append vector-copy vector-copy! vector-fill! vector-for-each vector-length vector-map vector-ref vector-set! vector? void when
with-exception-handler with-handler with-input-from-file with-output-to-file write write-bytevector write-char write-shared write-simple
write-string write-string-1 write-string-2 write-u8 zero?))

;; the primitives of its compiler
(for-each (lambda (s) (r7:hash-table-set! x:primitives s #t))
 '(%halt * + - / < <= = > >= Cyc-bytevector-copy Cyc-compilation-environment Cyc-current-exception-handler Cyc-cvar?
Cyc-default-exception-handler Cyc-display Cyc-end-thread! Cyc-fast-apply Cyc-fast-assoc Cyc-fast-char-eq Cyc-fast-char-gt Cyc-fast-char-gte
Cyc-fast-char-lt Cyc-fast-char-lte Cyc-fast-div Cyc-fast-eq Cyc-fast-gt Cyc-fast-gte Cyc-fast-list-1 Cyc-fast-list-2 Cyc-fast-list-3
Cyc-fast-list-4 Cyc-fast-lt Cyc-fast-lte Cyc-fast-member Cyc-fast-mul Cyc-fast-plus Cyc-fast-sub Cyc-fast-vector-2 Cyc-fast-vector-3
Cyc-fast-vector-4 Cyc-fast-vector-5 Cyc-flush-output-port Cyc-foreign-code Cyc-foreign-value Cyc-get-cvar Cyc-global-vars Cyc-has-cycle?
Cyc-if Cyc-installation-dir Cyc-macro? Cyc-opaque? Cyc-peek-char Cyc-read-char Cyc-read-line Cyc-set-cvar! Cyc-spawn-thread! Cyc-stderr
Cyc-stdin Cyc-stdout Cyc-string->utf8 Cyc-unsafe-car Cyc-unsafe-cdr Cyc-utf8->string Cyc-write Cyc-write-char apply assq assv boolean?
bytevector bytevector-append bytevector-length bytevector-u8-ref bytevector-u8-set! bytevector? caaaar caaadr caaar caadar caaddr caadr caar
cadaar cadadr cadar caddar cadddr caddr cadr car cdaaar cdaadr cdaar cdadar cdaddr cdadr cdar cddaar cddadr cddar cdddar cddddr cdddr cddr
cdr cell cell-get char->integer char? close-input-port close-output-port close-port command-line-arguments cons delete-file eof-object? eq?
equal? eqv? exit file-exists? integer->char integer? length list->string list->vector make-bytevector make-vector memq memv null?
number->string number? open-binary-input-file open-binary-output-file open-input-file open-output-file pair? port? procedure? real? set-car!
set-cdr! set-cell! set-global! set-global-unsafe! string->number string->symbol string-append string-cmp string-length string-ref
string-set! string? substring symbol->string symbol? system vector-length vector-ref vector-set! vector?))

(x:register! '* *)
(x:register! '+ +)
(x:register! '- -)
(x:register! '/ /)
(x:register! '< <)
(x:register! '<= <=)
(x:register! '= =)
(x:register! '> >)
(x:register! '>= >=)
(x:register! 'abs abs)
(x:register! 'acos acos)
(x:register! 'angle angle)
(x:register! 'any any)
(x:register! 'append append)
(x:register! 'apply apply)
(x:register! 'asin asin)
(x:register! 'assoc assoc)
(x:register! 'assq assq)
(x:register! 'assv assv)
(x:register! 'atan atan)
(x:register! 'binary-port? binary-port?)
(x:register! 'boolean=? boolean=?)
(x:register! 'boolean? boolean?)
(x:register! 'bytevector bytevector)
(x:register! 'bytevector-append bytevector-append)
(x:register! 'bytevector-copy bytevector-copy)
(x:register! 'bytevector-copy! bytevector-copy!)
(x:register! 'bytevector-length bytevector-length)
(x:register! 'bytevector-u8-ref bytevector-u8-ref)
(x:register! 'bytevector-u8-set! bytevector-u8-set!)
(x:register! 'bytevector? bytevector?)
(x:register! 'caaaar caaaar)
(x:register! 'caaadr caaadr)
(x:register! 'caaar caaar)
(x:register! 'caadar caadar)
(x:register! 'caaddr caaddr)
(x:register! 'caadr caadr)
(x:register! 'caar caar)
(x:register! 'cadaar cadaar)
(x:register! 'cadadr cadadr)
(x:register! 'cadar cadar)
(x:register! 'caddar caddar)
(x:register! 'cadddr cadddr)
(x:register! 'caddr caddr)
(x:register! 'cadr cadr)
(x:register! 'call-with-current-continuation call-with-current-continuation)
(x:register! 'call-with-input-file call-with-input-file)
(x:register! 'call-with-output-file call-with-output-file)
(x:register! 'call-with-port call-with-port)
(x:register! 'call-with-values call-with-values)
(x:register! 'call/cc call/cc)
(x:register! 'car car)
(x:register! 'cdaaar cdaaar)
(x:register! 'cdaadr cdaadr)
(x:register! 'cdaar cdaar)
(x:register! 'cdadar cdadar)
(x:register! 'cdaddr cdaddr)
(x:register! 'cdadr cdadr)
(x:register! 'cdar cdar)
(x:register! 'cddaar cddaar)
(x:register! 'cddadr cddadr)
(x:register! 'cddar cddar)
(x:register! 'cdddar cdddar)
(x:register! 'cddddr cddddr)
(x:register! 'cdddr cdddr)
(x:register! 'cddr cddr)
(x:register! 'cdr cdr)
(x:register! 'ceiling ceiling)
(x:register! 'char->integer char->integer)
(x:register! 'char-alphabetic? char-alphabetic?)
(x:register! 'char-ci<=? char-ci<=?)
(x:register! 'char-ci<? char-ci<?)
(x:register! 'char-ci=? char-ci=?)
(x:register! 'char-ci>=? char-ci>=?)
(x:register! 'char-ci>? char-ci>?)
(x:register! 'char-downcase char-downcase)
(x:register! 'char-foldcase char-foldcase)
(x:register! 'char-lower-case? char-lower-case?)
(x:register! 'char-numeric? char-numeric?)
(x:register! 'char-ready? char-ready?)
(x:register! 'char-upcase char-upcase)
(x:register! 'char-upper-case? char-upper-case?)
(x:register! 'char-whitespace? char-whitespace?)
(x:register! 'char<=? char<=?)
(x:register! 'char<? char<?)
(x:register! 'char=? char=?)
(x:register! 'char>=? char>=?)
(x:register! 'char>? char>?)
(x:register! 'char? char?)
(x:register! 'close-input-port close-input-port)
(x:register! 'close-output-port close-output-port)
(x:register! 'close-port close-port)
(x:register! 'command-line command-line)
(x:register! 'complex? complex?)
(x:register! 'cons cons)
(x:register! 'cos cos)
(x:register! 'current-error-port current-error-port)
(x:register! 'current-input-port current-input-port)
(x:register! 'current-jiffy current-jiffy)
(x:register! 'current-output-port current-output-port)
(x:register! 'current-second current-second)
(x:register! 'delete-file delete-file)
(x:register! 'denominator denominator)
(x:register! 'digit-value digit-value)
(x:register! 'dynamic-wind dynamic-wind)
(x:register! 'emergency-exit emergency-exit)
(x:register! 'eof-object eof-object)
(x:register! 'eof-object? eof-object?)
(x:register! 'eq? eq?)
(x:register! 'equal? equal?)
(x:register! 'eqv? eqv?)
(x:register! 'error error)
(x:register! 'error-object-irritants error-object-irritants)
(x:register! 'error-object-message error-object-message)
(x:register! 'error-object? error-object?)
(x:register! 'even? even?)
(x:register! 'every every)
(x:register! 'exact exact)
(x:register! 'exact-integer-sqrt exact-integer-sqrt)
(x:register! 'exact-integer? exact-integer?)
(x:register! 'exact? exact?)
(x:register! 'exit exit)
(x:register! 'exp exp)
(x:register! 'expt expt)
(x:register! 'features features)
(x:register! 'file-exists? file-exists?)
(x:register! 'finite? finite?)
(x:register! 'floor floor)
(x:register! 'floor-quotient floor-quotient)
(x:register! 'floor-remainder floor-remainder)
(x:register! 'floor/ floor/)
(x:register! 'flush-output-port flush-output-port)
(x:register! 'for-each for-each)
(x:register! 'gcd gcd)
(x:register! 'get-environment-variable get-environment-variable)
(x:register! 'get-environment-variables get-environment-variables)
(x:register! 'get-output-bytevector get-output-bytevector)
(x:register! 'get-output-string get-output-string)
(x:register! 'imag-part imag-part)
(x:register! 'inexact inexact)
(x:register! 'inexact? inexact?)
(x:register! 'infinite? infinite?)
(x:register! 'input-port-open? input-port-open?)
(x:register! 'input-port? input-port?)
(x:register! 'integer->char integer->char)
(x:register! 'integer? integer?)
(x:register! 'jiffies-per-second jiffies-per-second)
(x:register! 'lcm lcm)
(x:register! 'length length)
(x:register! 'list list)
(x:register! 'list->string list->string)
(x:register! 'list->vector list->vector)
(x:register! 'list-copy list-copy)
(x:register! 'list-ref list-ref)
(x:register! 'list-set! list-set!)
(x:register! 'list-tail list-tail)
(x:register! 'list? list?)
(x:register! 'log log)
(x:register! 'magnitude magnitude)
(x:register! 'make-bytevector make-bytevector)
(x:register! 'make-list make-list)
(x:register! 'make-parameter make-parameter)
(x:register! 'make-polar make-polar)
(x:register! 'make-rectangular make-rectangular)
(x:register! 'make-string make-string)
(x:register! 'make-vector make-vector)
(x:register! 'map map)
(x:register! 'max max)
(x:register! 'member member)
(x:register! 'memq memq)
(x:register! 'memv memv)
(x:register! 'min min)
(x:register! 'modulo modulo)
(x:register! 'nan? nan?)
(x:register! 'negative? negative?)
(x:register! 'newline newline)
(x:register! 'not not)
(x:register! 'null? null?)
(x:register! 'number->string number->string)
(x:register! 'number? number?)
(x:register! 'numerator numerator)
(x:register! 'odd? odd?)
(x:register! 'open-binary-input-file open-binary-input-file)
(x:register! 'open-binary-output-file open-binary-output-file)
(x:register! 'open-input-bytevector open-input-bytevector)
(x:register! 'open-input-file open-input-file)
(x:register! 'open-input-string open-input-string)
(x:register! 'open-output-bytevector open-output-bytevector)
(x:register! 'open-output-file open-output-file)
(x:register! 'open-output-string open-output-string)
(x:register! 'output-port-open? output-port-open?)
(x:register! 'output-port? output-port?)
(x:register! 'pair? pair?)
(x:register! 'peek-char peek-char)
(x:register! 'peek-u8 peek-u8)
(x:register! 'port? port?)
(x:register! 'positive? positive?)
(x:register! 'procedure? procedure?)
(x:register! 'quotient quotient)
(x:register! 'raise raise)
(x:register! 'raise-continuable raise-continuable)
(x:register! 'rational? rational?)
(x:register! 'rationalize rationalize)
(x:register! 'read-bytevector read-bytevector)
(x:register! 'read-bytevector! read-bytevector!)
(x:register! 'read-char read-char)
(x:register! 'read-line read-line)
(x:register! 'read-string read-string)
(x:register! 'read-u8 read-u8)
(x:register! 'real-part real-part)
(x:register! 'real? real?)
(x:register! 'remainder remainder)
(x:register! 'reverse reverse)
(x:register! 'round round)
(x:register! 'set-car! set-car!)
(x:register! 'set-cdr! set-cdr!)
(x:register! 'sin sin)
(x:register! 'sqrt sqrt)
(x:register! 'square square)
(x:register! 'string string)
(x:register! 'string->list string->list)
(x:register! 'string->number string->number)
(x:register! 'string->symbol string->symbol)
(x:register! 'string->utf8 string->utf8)
(x:register! 'string->vector string->vector)
(x:register! 'string-append string-append)
(x:register! 'string-ci<=? string-ci<=?)
(x:register! 'string-ci<? string-ci<?)
(x:register! 'string-ci=? string-ci=?)
(x:register! 'string-ci>=? string-ci>=?)
(x:register! 'string-ci>? string-ci>?)
(x:register! 'string-copy string-copy)
(x:register! 'string-copy! string-copy!)
(x:register! 'string-downcase string-downcase)
(x:register! 'string-fill! string-fill!)
(x:register! 'string-foldcase string-foldcase)
(x:register! 'string-for-each string-for-each)
(x:register! 'string-length string-length)
(x:register! 'string-map string-map)
(x:register! 'string-ref string-ref)
(x:register! 'string-set! string-set!)
(x:register! 'string-upcase string-upcase)
(x:register! 'string<=? string<=?)
(x:register! 'string<? string<?)
(x:register! 'string=? string=?)
(x:register! 'string>=? string>=?)
(x:register! 'string>? string>?)
(x:register! 'string? string?)
(x:register! 'substring substring)
(x:register! 'symbol->string symbol->string)
(x:register! 'symbol=? symbol=?)
(x:register! 'symbol? symbol?)
(x:register! 'tan tan)
(x:register! 'textual-port? textual-port?)
(x:register! 'truncate truncate)
(x:register! 'truncate-quotient truncate-quotient)
(x:register! 'truncate-remainder truncate-remainder)
(x:register! 'truncate/ truncate/)
(x:register! 'utf8->string utf8->string)
(x:register! 'values values)
(x:register! 'vector vector)
(x:register! 'vector->list vector->list)
(x:register! 'vector->string vector->string)
(x:register! 'vector-append vector-append)
(x:register! 'vector-copy vector-copy)
(x:register! 'vector-copy! vector-copy!)
(x:register! 'vector-fill! vector-fill!)
(x:register! 'vector-for-each vector-for-each)
(x:register! 'vector-length vector-length)
(x:register! 'vector-map vector-map)
(x:register! 'vector-ref vector-ref)
(x:register! 'vector-set! vector-set!)
(x:register! 'vector? vector?)
(x:register! 'with-exception-handler with-exception-handler)
(x:register! 'with-input-from-file with-input-from-file)
(x:register! 'with-output-to-file with-output-to-file)
(x:register! 'write-bytevector write-bytevector)
(x:register! 'write-char write-char)
(x:register! 'write-string write-string)
(x:register! 'write-u8 write-u8)
(x:register! 'zero? zero?)
(x:register! 'bignum? bignum?)
(x:register! 'cons-source cons-source)
(x:register! 'void void)
