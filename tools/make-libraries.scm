;; make-libraries.scm
;; Cyclone version , written for Scheme+ for Cyclone (from tools/make-libraries.scm of Scheme+ for s7)
;;
;; expands the libraries of Scheme+ (compiled and run by make , from the directory of the repository). The libraries (scheme-plus base)
;; (r7rs.scm , writer.scm , reader.scm) and (scheme-plus expander) are already compiled ; the files given are
;;   lib/scheme-plus/runtime-1.sld ... : the code of the libraries of (Scheme+) , that a converted program imports
;;   lib/scheme-plus/parser-1.sld ...  : the code of the other libraries : the parser of SRFI 105 , the type annotation , SRFI 110
;;   lib/scheme-plus/names.sld         : the procedures of the macros , and the names of the variables for the evaluator
;;   lib/curly-infix2prefix4cyclone.scm , lib/sweet-infix2prefix4cyclone.scm : the converters
;;   lib/tables.scm : the tables of the expander for all these libraries
;; with the name of a library , (Scheme+ def) for example , writes only its code on the standard output.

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

(import (scheme base) (scheme cxr) (scheme file) (scheme process-context) (scheme time) (scheme write) (scheme-plus base) (scheme-plus expander))

(define start (current-jiffy))
(define libraries
  '((Scheme+) (SRFI-105 SRFI-105-curly-infix) (SRFI-105 annot+) (SRFI-105 parser-common) (SRFI-105 cyclone-writer) (SRFI-110 kernel)
    (Scheme+ match) (Scheme+ array) (Scheme+ source-locations)))
(define wanted (if (pair? (cdr (command-line))) (map (lambda (s) (r7:read (r7:open-input-string s))) (cdr (command-line))) libraries)) ; only some libraries , to try them
(define only-some? (pair? (cdr (command-line))))
(x:verbose! only-some?)
(for-each (lambda (name) (if (not (x:find-library name)) (x:error "unknown library" name))) wanted)
(if only-some? (begin (for-each (lambda (n) (for-each (lambda (f) (x:write-code f (current-output-port))) (vector-ref (x:find-library n) 4))) wanted) (r7:exit 0)))

;; the runtime : the libraries needed by (Scheme+) , without the ones whose code uses the expander (used by the macros only)
(define all (x:needed libraries))
(define (prefix l) (x:library-prefix (vector-ref l 1)))
(define runtime
  (let turn ((ls '()) (l (x:needed '((Scheme+)))) (prefixes '("x:")))
    (cond ((null? l) (reverse ls))
	  ((x:uses-prefix? prefixes (vector-ref (car l) 4)) (turn ls (cdr l) (cons (prefix (car l)) prefixes)))
	  (else (turn (cons (car l) ls) (cdr l) prefixes)))))
(define others (r7:filter (lambda (l) (not (memq l runtime))) all))

(define standard-imports
  '((scheme base) (scheme char) (scheme complex) (scheme cxr) (scheme inexact) (scheme file) (scheme process-context) (scheme time) (scheme write)))
(define (put-line text port) (display text port) (write-char #\newline port))
(define (write-title file port)
  (put-line (string-append ";; " file " : made by make , from the sources of Scheme+ for Cyclone ; do not edit") port) (write-char #\newline port))
(define (defined-names forms)
  (r7:filter-map (lambda (f) (and (pair? f) (memq (car f) '(define define-c)) (if (pair? (cadr f)) (caadr f) (cadr f)))) forms))

;; the code of the libraries ls , with their constants
(define (code-of ls)
  (let ((known (r7:make-hash-table eq?)))
    (map (lambda (l) (cons (vector-ref l 1) (r7:append-map (lambda (form) (x:constants form known)) (vector-ref l 4)))) ls)))
(define (constant-name? s) (char=? (string-ref (symbol->string s) 0) #\%))

(define (write-library name imports code) ; code : ((title . forms) ...)
  (let ((file (string-append "lib/scheme-plus/" name ".sld")))
    (call-with-output-file file
      (lambda (port)
	(write-title file port)
	(put-line (string-append "(define-library (scheme-plus " name ")") port)
	(r7:pretty-print (cons 'import (append standard-imports imports)) port)
	(r7:pretty-print (cons 'export (r7:filter (lambda (s) (not (constant-name? s))) (r7:append-map (lambda (c) (defined-names (cdr c))) code))) port)
	(put-line "(begin" port)
	(for-each (lambda (c)
		    (write-char #\newline port)
		    (put-line (string-append ";; " (r7:object->string (car c))) port)
		    (for-each (lambda (form) (x:write-code form port)) (cdr c)))
		  code)
	(put-line "))" port)))))

;; the libraries ls in files name-1 , name-2 ... that Cyclone compiles in parallel ; gives their names ((scheme-plus name-1) ...)
(define (size x) (if (pair? x) (+ 1 (size (car x)) (size (cdr x))) 0))
(define part-size 20000)
(define (write-parts name imports ls)
  (let turn ((ls ls) (part '()) (n 0) (i 1) (done '()))
    (define (write-part)
      (let ((name (string-append name "-" (number->string i)))) (write-library name (append imports done) (code-of (reverse part))) (append done (list (list 'scheme-plus (string->symbol name))))))
    (if (null? ls)
	(if (null? part) done (write-part))
	(let ((k (size (vector-ref (car ls) 4))))
	  (if (and (pair? part) (> (+ n k) part-size))
	      (turn ls '() 0 (+ i 1) (write-part))
	      (turn (cdr ls) (cons (car ls) part) (+ n k) i done))))))

(define runtime-parts (write-parts "runtime" '((scheme-plus base)) runtime))
(define parser-parts (write-parts "parser" (append '((scheme-plus base) (scheme-plus expander)) runtime-parts) others))

;; the tables , and the procedures of the macros made by er-macro-transformer
(define transformers '())
(define transformer-count 0)
(call-with-output-file "lib/tables.scm"
  (lambda (port)
    (write-title "lib/tables.scm" port)
    (put-line (r7:object->string (list 'parts runtime-parts (append '((scheme-plus expander)) parser-parts '((scheme-plus names))))) port)
    (x:dump-tables all runtime port
      (lambda (code) (set! transformers (cons code transformers)) (set! transformer-count (+ transformer-count 1)) (- transformer-count 1)))))

(define assigned ; the variables of the libraries assigned by their code
  (let ((t (r7:make-hash-table eq?)))
    (for-each (lambda (l) (let walk ((x (vector-ref l 4)))
			    (if (pair? x) (begin (if (and (eq? (car x) 'set!) (pair? (cdr x)) (symbol? (cadr x))) (r7:hash-table-set! t (cadr x) #t)) (if (not (eq? (car x) 'quote)) (begin (walk (car x)) (walk (cdr x))))))))
	      all)
    t))
(define (transformer-name i) (string->symbol (string-append "x:transformer-" (number->string i))))
(define (variables-of l) ; the ones that a macro of the user can name : in the runtime any one , in the parser the ones exported
  (if (memq l runtime)
      (defined-names (vector-ref l 4))
      (let ((names (defined-names (vector-ref l 4))))
	(r7:filter-map (lambda (p) (let ((m (cdr p))) (and (vector? m) (eq? (vector-ref m 0) 'var) (memq (vector-ref m 1) names) (vector-ref m 1)))) (vector-ref l 3)))))
(define all-parts (append '((scheme-plus base) (scheme-plus expander)) runtime-parts parser-parts))
(write-library "names" all-parts
  (let ((known (r7:make-hash-table eq?)))
    (list
     (cons "the procedures of the macros" 
	   (append
	    (r7:append-map (lambda (code i) (x:constants (list 'define (transformer-name i) code) known)) (reverse transformers) (r7:iota transformer-count))
	    (list (list 'x:transformers! (cons 'list (map transformer-name (r7:iota transformer-count)))))))
     (cons "the variables , for the evaluator"
	   (r7:append-map
	    (lambda (l)
	      (map (lambda (n) (if (r7:table-ref assigned n) (list 'x:register-variable! (list 'quote n) (list 'lambda '() n)) (list 'x:register! (list 'quote n) n))) (variables-of l)))
	    all)))))

(for-each
 (lambda (name)
   (let ((file (string-append "lib/" name)) (known (r7:make-hash-table eq?)))
     (call-with-output-file file
       (lambda (port)
	 (write-title file port)
	 (r7:pretty-print (cons 'import (append standard-imports all-parts '((scheme-plus names)))) port)
	 (put-line "(x:load-tables (string-append (get-environment-variable \"SCHEME_PLUS_CYCLONE_HOME\") \"/lib/tables.scm\"))" port)
	 (put-line "(x:evaluate! #f)" port)
	 (x:program (x:read-file name) (lambda (form) (for-each (lambda (f) (x:write-code f port)) (x:constants form known))))))))
 '("curly-infix2prefix4cyclone.scm" "sweet-infix2prefix4cyclone.scm"))
(x:message (length all) "libraries expanded in" (quotient (exact (round (- (current-jiffy) start))) (quotient (jiffies-per-second) 1000)) "ms")
(r7:exit 0)
