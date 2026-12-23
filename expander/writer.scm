;; writer.scm
;; Cyclone version , written for Scheme+ for Cyclone (from expander/writer.scm of Scheme+ for s7)
;;
;; r7:write writes the data as R7RS : the flonums with all their digits , the symbols between | | when they can not be read
;; otherwise. r7:pretty-print writes code on several lines. This file is a part of the library (lib r7rs).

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


(define (r7:odd-character? c) (or (char<=? c #\space) (memv c '(#\( #\) #\[ #\] #\{ #\} #\" #\; #\' #\` #\, #\| #\\ #\delete))))
(define (r7:symbol->text s)
  (let* ((t (symbol->string s)) (l (r7:string->list t)))
    (if (or (null? l) (r7:any r7:odd-character? l) (char=? (car l) #\#) (string=? t ".") (r7:string->number t))
	(let ((p (open-output-string)))
	  (write-char #\| p)
	  (for-each (lambda (c)
		      (case c
			((#\| #\\) (write-char #\\ p) (write-char c p))
			((#\newline) (display "\\n" p))
			((#\tab) (display "\\t" p))
			((#\return) (display "\\r" p))
			(else (write-char c p))))
		    l)
	  (write-char #\| p)
	  (get-output-string p))
	t)))

(define r7:abbreviations '((quote . "'") (quasiquote . "`") (unquote . ",") (unquote-splicing . ",@")))
(define (r7:abbreviation x) (and (pair? x) (pair? (cdr x)) (null? (cddr x)) (symbol? (car x)) (let ((a (assq (car x) r7:abbreviations))) (and a (cdr a)))))

(define r7:character-names
  '((#\space . "space") (#\newline . "newline") (#\tab . "tab") (#\return . "return") (#\null . "null") (#\alarm . "alarm")
    (#\backspace . "backspace") (#\delete . "delete") (#\escape . "escape")))
(define (r7:put-string s port)
  (write-char #\" port)
  (r7:string-for-each
   (lambda (c)
     (case c
       ((#\" #\\) (write-char #\\ port) (write-char c port))
       ((#\newline) (display "\\n" port))
       ((#\tab) (display "\\t" port))
       ((#\return) (display "\\r" port))
       (else (write-char c port))))
   s)
  (write-char #\" port))

;; the name written for a record (<point> : #<point>) , a record type , an error object , a promise ...
(define (r7:object-name x)
  (define (text x) (r7:call-with-output-string (lambda (p) (r7:display x p))))
  (cond ((r7:error-object? x) (string-append "error " (text (r7:error-object-message x))))
	((r7:rtd? x) (string-append "record-type " (text (r7:rtd-name x))))
	((r7:record-rtd x) =>
	 (lambda (rtd)
	   (let* ((t (text (r7:rtd-name rtd))) (n (string-length t)))
	     (if (and (> n 2) (char=? (string-ref t 0) #\<) (char=? (string-ref t (- n 1)) #\>)) (substring t 1 (- n 1)) t))))
	(else "record")))

;; mode : write , display , or code (a form of the converted program : ' is not abbreviated in a datum)
(define (r7:put x port mode)
  (cond ((symbol? x) (display (if (eq? mode 'display) (symbol->string x) (r7:symbol->text x)) port))
	((pair? x)
	 (let ((a (and (or (not (eq? mode 'code)) (eq? (car x) 'quote)) (r7:abbreviation x))))
	   (if a
	       (begin (display a port) (r7:put (cadr x) port (if (eq? mode 'code) 'data mode)))
	       (begin
		 (write-char #\( port)
		 (r7:put (car x) port mode)
		 (let turn ((l (cdr x)))
		   (cond ((pair? l) (write-char #\space port) (r7:put (car l) port mode) (turn (cdr l)))
			 ((not (null? l)) (display " . " port) (r7:put l port mode))))
		 (write-char #\) port)))))
	((null? x) (display "()" port))
	((string? x) (if (eq? mode 'display) (display x port) (r7:put-string x port)))
	((char? x)
	 (if (eq? mode 'display)
	     (write-char x port)
	     (begin (display "#\\" port) (let ((name (assv x r7:character-names))) (if name (display (cdr name) port) (write-char x port))))))
	((r7:exact-integer? x) (display x port))
	((number? x) (display (r7:number->string x) port))
	((vector? x) (display "#" port) (r7:put (vector->list x) port mode))
	((r7:record? x) (display "#<" port) (display (r7:object-name x) port) (write-char #\> port))
	((eof-object? x) (display "#<eof>" port))
	((eq? x (if #f #f)) (display "#<void>" port))
	((r7:procedure? x) (display "#<procedure>" port))
	((eq? mode 'display) (display x port))
	(else (write x port))))

(define-c r7:cycle?
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, Cyc_has_cycle(x)); ")
(define (r7:write x . port)
  (let ((port (if (pair? port) (car port) (r7:current-output-port))))
    (if (and (pair? x) (eq? #t (r7:cycle? x))) (write x port) (r7:put x port 'write))))
(define (r7:display x . port)
  (let ((port (if (pair? port) (car port) (r7:current-output-port))))
    (if (and (pair? x) (eq? #t (r7:cycle? x))) (display x port) (r7:put x port 'display))))
(define (r7:write-simple x . port) (apply r7:write x port))
(define (r7:write-shared x . port) (apply r7:write x port))
(define (r7:object->string x . write?) (r7:call-with-output-string (lambda (p) (if (and (pair? write?) (not (car write?))) (r7:display x p) (r7:write x p)))))


;; ---------- the code on several lines

(define (r7:flat x mode) (r7:call-with-output-string (lambda (p) (r7:put x p mode))))

;; the number of characters of x on one line , or a number greater than limit when it is greater
(define (r7:width x limit mode)
  (let walk ((x x) (n 0))
    (cond ((> n limit) n)
	  ((pair? x)
	   (let turn ((l x) (n (+ n 2)))
	     (cond ((> n limit) n)
		   ((pair? l) (turn (cdr l) (+ (walk (car l) n) 1)))
		   ((null? l) n)
		   (else (walk l (+ n 2))))))
	  (else (+ n (string-length (r7:flat x mode)))))))

(define r7:line-width 120)
(define r7:body-forms ; the number of elements on the first line , the body is indented by 2
  '((define . 1) (lambda . 1) (let . 1) (let* . 1) (letrec . 1) (letrec* . 1) (when . 1) (unless . 1) (do . 2) (case . 1) (define-library . 1)
    (define-syntax . 1) (syntax-rules . 1) (def . 1) (let-values . 1) (let*-values . 1) (parameterize . 1) (begin . 0)))

(define (r7:pretty-print x . port+mode)
  (define out (if (pair? port+mode) (car port+mode) (r7:current-output-port)))
  (define mode (if (and (pair? port+mode) (pair? (cdr port+mode))) (cadr port+mode) 'write))
  (define (new-line column) (write-char #\newline out) (let turn ((i 0)) (if (< i column) (begin (write-char #\space out) (turn (+ i 1))))))
  (define (fits? x column) (<= (r7:width x (- r7:line-width column) mode) (- r7:line-width column)))
  (define (put x column) ; column : where x begins
    (cond ((or (not (pair? x)) (fits? x column)) (r7:put x out mode))
	  ((and (or (not (eq? mode 'code)) (eq? (car x) 'quote)) (r7:abbreviation x)) =>
	   (lambda (a) (display a out) (r7:put (cadr x) out (if (eq? mode 'code) 'data mode))))
	  ((and (symbol? (car x)) (pair? (cdr x)))
	   (let* ((head (r7:symbol->text (car x))) (n (string-length head)) (body (assq (car x) r7:body-forms)))
	     (write-char #\( out)
	     (display head out)
	     (cond (body
		    (let turn ((l (cdr x)) (k (if (and (eq? (car x) 'let) (symbol? (cadr x))) 2 (cdr body))) (c (+ column n 2)))
		      (if (and (> k 0) (pair? l))
			  (begin (write-char #\space out)
				 (put (car l) c)
				 (turn (cdr l) (- k 1) (if (pair? (car l)) c (+ c (string-length (r7:flat (car l) mode)) 1))))
			  (others l (+ column 2)))))
		   ((< n 24)
		    (write-char #\space out)
		    (put (cadr x) (+ column n 2))
		    (others (cddr x) (+ column n 2)))
		   (else (others (cdr x) (+ column 2))))))
	  (else (write-char #\( out) (put (car x) (+ column 1)) (others (cdr x) (+ column 1)))))
  (define (others l column)
    (cond ((pair? l) (new-line column) (put (car l) column) (others (cdr l) column))
	  (else (if (not (null? l)) (begin (new-line column) (display ". " out) (put l (+ column 2)))) (write-char #\) out))))
  (put x 0)
  (write-char #\newline out))
