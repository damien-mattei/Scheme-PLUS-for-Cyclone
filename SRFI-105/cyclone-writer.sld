;; cyclone-writer.sld
;; Cyclone version , written for Scheme+ for Cyclone

;; The writer of the converted code , shared by the converters of Scheme+ for Cyclone (curly-infix2prefix4cyclone.scm , SRFI 105 , and
;; sweet-infix2prefix4cyclone.scm , SRFI 110) : expand-and-write writes a program with all its macros expanded , plain Cyclone code , after
;; the code of the libraries of the user that it imports ; write-form writes a form in prefix Scheme with the macros of Scheme+
;; (option --prefix of the converters , and the libraries). The procedures x: are those of expander/expander.scm.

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


(define-library (SRFI-105 cyclone-writer)

  (import
	(scheme base)
	(scheme write)
	(scheme file)
	(scheme process-context)
	(only (srfi 1) any every filter)
	(only (Scheme+ cyclone-names) pretty-print make-equal-hash-table)
	(only (cyclone base) x:program x:write-code x:constants x:uses-prefix? x:library-prefix x:runtime-parts x:parser-parts x:extra-imports x:needed x:imports-of x:library-name x:library-code x:library-path x:directory
	      x:file-directory x:compiled? set-library-path!))

  (export write-form expand-and-write only-libraries?)

  (begin

    ;; write a form of the converted code on the port
    (define (write-form expr port) (pretty-print expr port))

    ;; a file that contains only define-library : it is imported by programs , it can not be run
    (define (only-libraries? forms)
      (and (pair? forms) (every (lambda (f) (and (pair? f) (eq? (car f) 'define-library))) forms)))

    (define standard-imports
      '((scheme base) (scheme char) (scheme complex) (scheme cxr) (scheme inexact) (scheme file) (scheme process-context) (scheme time)
	(scheme write) (scheme-plus base)))

    ;; the program (its forms) , converted from the file src , for Cyclone : it imports the compiled libraries of Scheme+ (the
    ;; directory lib/ of the repository , given by the option -A of cyclone , as the script cyclone+ does)
    (define (expand-and-write forms src directories port)
      (let ((code '()) (known (make-equal-hash-table)))
	(define (write-code c) (for-each (lambda (f) (x:write-code f port)) (x:constants c known)))
	(define (definition? f) (and (pair? f) (memq (car f) '(define define-c)) #t))
	(define count 0)
	(define (write-group group) ; group : expressions , the last one first
	  (set! count (+ count 1))
	  (let ((name (string->symbol (string-append "%run-" (number->string count)))))
	    (x:write-code (cons 'define (cons (list name) (reverse group))) port)
	    (x:write-code (list name) port)))
	;; Cyclone compiles the expressions of a program as one procedure , in a time that grows as the square of its size : in a program
	;; with many expressions , those that follow each other are put by 8 in procedures
	(define (write-program code)
	  (let loop ((l (apply append (map (lambda (c) (x:constants c known)) code))) (group '()) (n 0))
	    (cond ((or (null? l) (= n 8))
		   (if (pair? group) (write-group group))
		   (if (pair? l) (loop l '() 0)))
		  ((not (definition? (car l))) (loop (cdr l) (cons (car l) group) (+ n 1)))
		  ((and (symbol? (cadr (car l))) (char=? (string-ref (symbol->string (cadr (car l))) 0) #\%)) ; a constant
		   (x:write-code (car l) port) (loop (cdr l) group n))
		  (else (if (pair? group) (write-group group)) (x:write-code (car l) port) (loop (cdr l) '() 0)))))
	(set-library-path! (append directories (list (x:file-directory src))))
	(parameterize ((x:directory (x:file-directory src)))
	  (x:program forms (lambda (c) (set! code (cons c code)))))
	(display ";; converted by Scheme+ for Cyclone from " port) (display src port) (newline port)
	(let* ((names (x:imports-of forms)) (libraries (x:needed names)))
	  (write-form
	   (cons 'import
		 (append standard-imports x:runtime-parts
			 (if (x:uses-prefix? (cons "x:" (map (lambda (l) (x:library-prefix (x:library-name l))) (filter (lambda (l) (eq? (x:library-code l) 'parser)) libraries)))
					     (cons code (map x:library-code (filter (lambda (l) (not (x:compiled? l))) libraries))))
			     x:parser-parts
			     '())
			 (x:extra-imports names)))
	   port)
	  (for-each (lambda (l)
		      (display ";; library " port) (write (x:library-name l) port) (newline port)
		      (for-each write-code (x:library-code l)))
		    (filter (lambda (l) (not (x:compiled? l))) libraries)))
	(display ";; program" port) (newline port)
	(if (> (length (filter (lambda (c) (not (definition? c))) code)) 40) (write-program (reverse code)) (for-each write-code (reverse code)))))

  ) ; end begin
) ; end library
