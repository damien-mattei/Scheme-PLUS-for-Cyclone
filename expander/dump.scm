;; dump.scm
;; Cyclone version , written for Scheme+ for Cyclone (from expander/dump.scm of Scheme+ for s7)
;;
;; make writes the expanded libraries in files (tools/make-libraries.scm) : the code , plain Scheme that Cyclone compiles , and the
;; tables of the expander (x:dump-tables) that give back the libraries with their macros to a program that imports them , without
;; their sources.
;;
;; The meanings (expander.scm) are compared with eq? : each one is written once , in a vector , and named by its index. An alias (an
;; identifier renamed by a macro) is written as the symbol %N:name , and put again in r7:identifiers when the file is loaded. A table
;; keeps only the names that the macros of the library can write.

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



;; ---------- the constants : Cyclone writes a flonum with 15 digits in the C code , and computes (+ 0.1 0.2) before the execution ,
;; with 15 digits too : a flonum becomes a global variable , (define %0.1 (r7:real "0.1")) , but the integers up to 1000 , exact with
;; their digits. Also a datum with a flonum or a symbol between | |. known : a table of the variables already defined in the file ;
;; gives (definition ... form) ; / is r7:div , never computed in advance. A primitive used as a value , (map car l) , is a global
;; variable too , %car : the compiler of Cyclone 0.36.0 writes a wrong code for (define (f op a) (op a)) (f - 3)

(define (x:plain-flonum? x) (and (= x x) (<= (abs x) 1000) (= x (floor x)) (not (string=? (r7:number->string x) "-0.0"))))
(define (x:constants form known)
  (define definitions '())
  (define (constant! text value)
    (let ((name (string->symbol (string-append "%" text))))
      (if (not (r7:table-ref known name))
	  (begin (r7:hash-table-set! known name #t) (set! definitions (cons (list 'define name value) definitions))))
      name))
  (define (inline! x form)
    (let ((name (string->symbol (string-append "%" (symbol->string x)))))
      (if (not (r7:table-ref known name))
	  (begin (r7:hash-table-set! known name #t) (set! definitions (cons (cons 'define-c (cons name (cddr form))) definitions))))
      name))
  (define (number x)
    (cond ((r7:flonum? x) (if (x:plain-flonum? x) x (let ((t (r7:number->string x))) (constant! t (cond ((not (= x x)) 'r7:nan) ((= x r7:infinity) 'r7:infinity) (else (list 'r7:real t)))))))
	  ((r7:complex-number? x) (let ((t (r7:number->string x))) (constant! t (list 'r7:datum t))))
	  (else x)))
  (define (odd? x) ; a datum that Cyclone can not write
    (cond ((pair? x) (or (odd? (car x)) (odd? (cdr x))))
	  ((symbol? x) (or (char=? (string-ref (r7:symbol->text x) 0) #\|) (string->number (symbol->string x))))
	  ((r7:flonum? x) (not (x:plain-flonum? x)))
	  ((number? x) (r7:complex-number? x))
	  ((vector? x) (r7:any odd? (vector->list x)))
	  (else #f)))
  (define (datum x)
    (if (odd? x)
	(begin (set! x:datum-count (+ x:datum-count 1)) (constant! (string-append "datum-" (number->string x:datum-count)) (list 'r7:datum (r7:object->string x))))
	(list 'quote x)))
  (define (operation op args) ; the call of a primitive
    (cond ((and (eq? op '-) (pair? args) (null? (cdr args)) (not (number? (car args)))) (list '* -1 (car args))) ; (- 0.0) of Cyclone is 0.0
          ((or (not (eq? op 'r7:/)) (null? args)) (cons op args))
	  ((null? (cdr args)) (list (walk 'r7:div) 1 (car args)))
	  (else (r7:fold (lambda (b a) (list (walk 'r7:div) a b)) (car args) (cdr args)))))
  (define (walk x)
    (cond ((pair? x)
	   (cond ((eq? (car x) 'quote) (datum (cadr x)))
		 ((and (symbol? (car x)) (or (eq? (car x) 'r7:/) (r7:table-ref x:primitives (car x)))) (operation (car x) (map walk (cdr x))))
		 ((eq? (car x) 'case) (cons 'case (cons (walk (cadr x)) (map (lambda (c) (cons (car c) (walk (cdr c)))) (cddr x)))))
		 (else (let turn ((l x)) (cond ((pair? l) (cons (walk (car l)) (turn (cdr l)))) ((null? l) l) (else (walk l)))))))
	  ((symbol? x)
	   (cond ((r7:table-ref x:primitives x) (constant! (symbol->string x) (list 'r7:primitive (list 'quote x) x)))
		 ((r7:table-ref x:inlines x) => (lambda (form) (inline! x form)))
		 (else x)))
	  ((vector? x) (datum x))
	  ((number? x) (number x))
	  (else x)))
  (let ((new (walk form))) (append (reverse definitions) (list new))))
(define x:datum-count 0)
;; the procedures of expander/r7rs.scm written in C with an inline version : Cyclone puts it in the place of the call only in the file where
;; it is defined , so (r7:fl+ a b) is written (%r7:fl+ a b) with the definition of %r7:fl+ before (lib/names.scm , made by tools/library.sh)
(define x:inlines (r7:make-hash-table eq?))
(define (x:inline! form) (if (= (length form) 6) (r7:hash-table-set! x:inlines (cadr form) form)))
(define x:primitives (r7:make-hash-table eq?)) ; expander/cyclone-names.scm

(define (x:write-code form port) (r7:pretty-print form port 'code))

;; ---------- the tables

(define (x:dump-tables ls runtime port transformer!) ; runtime : the libraries of the runtime (the other ones are in the parser)
  ;; transformer! gets the code of a procedure of a macro , that is compiled in the library of the parser , and gives its number
  (let ((index (r7:make-hash-table eq?)) (count 0) (renamed (r7:make-hash-table eq?)) (aliases '()) (rename-count 0)
	(tops (map (lambda (l) (vector-ref l 2)) ls)) (names (r7:make-hash-table eq?)))
    (define (emit x) (r7:put x port 'write) (write-char #\newline port))
    (define (top-index env)
      (let loop ((l tops) (i 0))
	(cond ((null? l) (if (eq? (vector-ref env 2) 'core) -1 (x:error "dump : a macro of a body or of a program:" env)))
	      ((eq? (car l) env) i)
	      (else (loop (cdr l) (+ i 1))))))
    ;; the datum of a macro , with the new symbols of the aliases
    (define (clean x)
      (cond ((pair? x) (cons (clean (car x)) (clean (cdr x))))
	    ((vector? x) (list->vector (map clean (vector->list x))))
	    ((and (symbol? x) (r7:table-ref r7:identifiers x))
	     => (lambda (a)
		  (or (r7:table-ref renamed x)
		      (let ((new (begin (set! rename-count (+ rename-count 1)) (string->symbol (string-append "%" (number->string rename-count) ":" (symbol->string (r7:base-name x)))))))
			(r7:hash-table-set! renamed x new)
			(let ((base (clean (car a)))) (set! aliases (cons (list new base (top-index (cdr a))) aliases)))
			new))))
	    (else x)))
    ;; the names written by the macros , in the table names (and the aliases themselves)
    (define (note! x)
      (cond ((pair? x) (note! (car x)) (note! (cdr x)))
	    ((vector? x) (for-each note! (vector->list x)))
	    ((symbol? x)
	     (if (not (r7:table-ref names x))
		 (begin (r7:hash-table-set! names x #t) (let ((a (r7:table-ref r7:identifiers x))) (if a (note! (car a)))))))))
    (define (meaning m) ; its index
      (or (r7:table-ref index m)
	  (let ((spec (case (vector-ref m 0)
			((special) (list 'special (vector-ref m 1)))
			((var) (list 'var (vector-ref m 1) (if (memq (vector-ref m 3) tops) (top-index (vector-ref m 3)) -1)))
			((macro)
			 (list 'macro
			       (let ((source (vector-ref m 3))) (if (eq? (car source) 'procedure) (list 'procedure (transformer! (cadr source))) (clean source)))
			       (top-index (vector-ref m 2)))))))
	    (r7:hash-table-set! index m count)
	    (set! count (+ count 1))
	    (emit (list 'meaning spec))
	    (- count 1))))
    (for-each (lambda (env) (for-each (lambda (p) (let ((m (cdr p))) (if (and (eq? (x:kind m) 'macro) (eq? (vector-ref m 2) env)) (note! (vector-ref m 3))))) (r7:table-entries (vector-ref env 1)))) tops)
    (emit (list 'tops (map (lambda (l) (vector-ref l 1)) ls)))
    (let* ((tables (map (lambda (env)
			  (r7:filter-map (lambda (p) (and (vector? (cdr p)) (r7:table-ref names (car p)) (cons (clean (car p)) (meaning (cdr p))))) (r7:table-entries (vector-ref env 1))))
			tops))
	   (exports (map (lambda (l) (map (lambda (p) (cons (car p) (if (vector? (cdr p)) (meaning (cdr p)) (cdr p)))) (vector-ref l 3))) ls)))
      (for-each (lambda (l table exports i)
		  (emit (list 'library i table exports (vector-ref l 5) (if (memq l runtime) 'runtime 'parser))))
		ls tables exports (r7:iota (length ls))))
    (emit (list 'aliases aliases))))


;; ---------- the forms of the file of the tables

(define x:transformers #f) ; the vector of the compiled procedures of the macros made by er-macro-transformer (lib/scheme-plus/names.sld)
(define x:runtime-parts '()) ; the names of the compiled libraries (lib/scheme-plus/) of the runtime , of the parser
(define x:parser-parts '())
;; does the code name a variable with one of these prefixes ?
(define (x:uses-prefix? prefixes code)
  (let walk ((x code))
    (cond ((pair? x) (if (eq? (car x) 'quote) #f (or (walk (car x)) (walk (cdr x)))))
	  ((symbol? x) (let ((s (symbol->string x))) (r7:any (lambda (p) (r7:string-prefix? p s)) prefixes)))
	  (else #f))))
(define (x:transformers! l) (set! x:transformers (list->vector l)))
(define (x:load-tables file)
  (r7:call-with-input-file file
    (lambda (port)
      (let next ()
	(let ((form (r7:read port)))
	  (if (not (eof-object? form))
	      (let ((args (cdr form)))
		(case (car form)
		  ((parts) (set! x:runtime-parts (car args)) (set! x:parser-parts (cadr args)))
		  ((meaning) (x:load-meaning (car args)))
		  ((tops) (x:load-tops (car args)))
		  ((library) (apply x:load-library-tables args))
		  ((aliases) (x:load-aliases (car args))))
		(next))))))))

(define x:loaded-tops #f)
(define x:loaded-names #f)
(define x:loaded-meanings #f)
(define x:loaded-count 0)
(define (x:load-tops names)
  (set! x:loaded-names (list->vector names))
  (set! x:loaded-tops (list->vector (map x:top names)))
  (set! x:loaded-meanings (make-vector 4096 #f))
  (set! x:loaded-count 0))
(define (x:loaded-top i) (if (< i 0) x:core (vector-ref x:loaded-tops i)))
(define (x:load-meaning spec)
  (if (= x:loaded-count (vector-length x:loaded-meanings)) (set! x:loaded-meanings (vector-append x:loaded-meanings (make-vector x:loaded-count #f))))
  (vector-set! x:loaded-meanings x:loaded-count
	       (case (car spec)
		 ((special) (r7:table-ref (vector-ref x:core 1) (cadr spec)))
		 ((var) (if (< (caddr spec) 0) (x:base-variable (cadr spec)) (vector 'var (cadr spec) 'defined (x:loaded-top (caddr spec)))))
		 (else
			(x:make-macro (if (eq? (caadr spec) 'procedure) (list 'procedure (vector-ref x:transformers (cadadr spec))) (cadr spec))
				      (x:loaded-top (caddr spec))))))
  (set! x:loaded-count (+ x:loaded-count 1)))
(define (x:load-library-tables i table exports imports file)
  (let* ((env (x:loaded-top i)) (names (vector-ref env 1)) (name (vector-ref x:loaded-names i)))
    (for-each (lambda (p) (r7:hash-table-set! names (car p) (vector-ref x:loaded-meanings (cdr p)))) table)
    (r7:hash-table-set! x:libraries name
		     (vector 'library name env (map (lambda (p) (cons (car p) (if (integer? (cdr p)) (vector-ref x:loaded-meanings (cdr p)) (cdr p)))) exports)
			     file imports)))) ; no code : it is loaded before
(define (x:load-aliases aliases)
  (for-each (lambda (a) (r7:hash-table-set! r7:identifiers (car a) (cons (cadr a) (x:loaded-top (caddr a))))) aliases))
