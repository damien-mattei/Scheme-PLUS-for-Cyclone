;; reader.scm
;; Cyclone version , written for Scheme+ for Cyclone (from expander/reader.scm of Scheme+ for s7)
;;
;; r7:read reads a datum of R7RS : the numbers with all their digits , the symbols nan , inf ... (numbers for the reader of Cyclone) ,
;; [ ] and { } as parentheses , #' #` #, , and any other token beginning with # as a symbol (#:key). This file is a part of the
;; library (lib r7rs).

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

(define r7:read
  (let ((delimiters (list #\space #\tab #\newline #\return #\x0c #\( #\) #\[ #\] #\{ #\} #\" #\; #\'))
	(closing (list 'closing)) ; unique objects
	(dot (list 'dot))
	(nothing (list 'nothing))
	(names '(("space" . 32) ("newline" . 10) ("tab" . 9) ("return" . 13) ("null" . 0) ("nul" . 0) ("alarm" . 7) ("backspace" . 8)
		 ("delete" . 127) ("escape" . 27) ("altmode" . 27) ("linefeed" . 10) ("page" . 12) ("rubout" . 127))))

    (define (fail port message . args)
      (r7:raise (r7:make-error-object 'read-error
				      (string-append message (let ((line (vector-ref (r7:port-location port) 0))) (if line (string-append " , line " (number->string line)) "")))
				      args)))

    (define (delimiter? c) (or (eof-object? c) (memv c delimiters)))

    (define (blanks port) ; goes to the next character of a datum
      (let ((c (r7:peek-char port)))
	(cond ((eof-object? c) c)
	      ((r7:char-whitespace? c) (r7:read-char port) (blanks port))
	      ((char=? c #\;) (let skip ((c (r7:read-char port))) (if (not (or (eof-object? c) (char=? c #\newline))) (skip (r7:read-char port)))) (blanks port))
	      (else c))))

    (define (block-comment port)
      (let turn ((c (r7:read-char port)) (depth 1))
	(cond ((eof-object? c) (fail port "end of the file in a comment #|"))
	      ((and (char=? c #\|) (eqv? (r7:peek-char port) #\#))
	       (r7:read-char port)
	       (if (> depth 1) (turn (r7:read-char port) (- depth 1))))
	      ((and (char=? c #\#) (eqv? (r7:peek-char port) #\|)) (r7:read-char port) (turn (r7:read-char port) (+ depth 1)))
	      (else (turn (r7:read-char port) depth)))))

    (define (token port) ; the characters up to a delimiter ; a part between | | is taken as it is
      (let ((symbol? #f))
	(let ((s (r7:call-with-output-string
		  (lambda (out)
		    (let turn ()
		      (let ((c (r7:peek-char port)))
			(cond ((delimiter? c) #f)
			      ((char=? c #\|) (r7:read-char port) (set! symbol? #t) (display (string-until port #\|) out) (turn))
			      (else (write-char (r7:read-char port) out) (turn)))))))))
	  (cons s symbol?))))

    (define (string-until port end)
      (r7:call-with-output-string
       (lambda (out)
	 (let turn ()
	   (let ((c (r7:read-char port)))
	     (cond ((eof-object? c) (fail port "end of the file in a string or a symbol"))
		   ((char=? c end) #f)
		   ((char=? c #\\)
		    (let ((e (r7:read-char port)))
		      (case e
			((#\n) (write-char #\newline out)) ((#\t) (write-char #\tab out)) ((#\r) (write-char #\return out))
			((#\a) (write-char (integer->char 7) out)) ((#\b) (write-char (integer->char 8) out))
			((#\0) (write-char (integer->char 0) out))
			((#\x #\X)
			 (let ((hex (let digits ((l '())) (let ((d (r7:read-char port))) (if (or (eof-object? d) (char=? d #\;)) (list->string (reverse l)) (digits (cons d l)))))))
			   (write-char (integer->char (or (r7:string->number hex 16) (fail port "bad \\x escape"))) out)))
			((#\newline) (let skip () (if (memv (r7:peek-char port) '(#\space #\tab)) (begin (r7:read-char port) (skip)))))
			((#\space #\tab)
			 (let skip () (if (memv (r7:peek-char port) '(#\space #\tab)) (begin (r7:read-char port) (skip))))
			 (if (eqv? (r7:peek-char port) #\newline) (r7:read-char port))
			 (let skip () (if (memv (r7:peek-char port) '(#\space #\tab)) (begin (r7:read-char port) (skip)))))
			(else (write-char e out))))
		    (turn))
		   (else (write-char c out) (turn))))))))

    (define (atom port)
      (let* ((t (token port)) (s (car t)))
	(cond ((cdr t) (string->symbol s))
	      ((string=? s ".") dot)
	      ((r7:string->number s))
	      (else (string->symbol s)))))

    (define (read-list port end)
      (let turn ((l '()))
	(let ((x (datum port)))
	  (cond ((eof-object? x) (fail port "end of the file in a list"))
		((and (pair? x) (eq? (car x) closing))
		 (if (char=? (cdr x) end) (reverse l) (fail port "a parenthesis closed by another one:" end (cdr x))))
		((eq? x dot)
		 (let* ((tail (one port)) (e (let next () (let ((e (datum port))) (if (eq? e nothing) (next) e)))))
		   (if (and (pair? e) (eq? (car e) closing)) (append (reverse l) tail) (fail port "bad dotted list"))))
		((eq? x nothing) (turn l))
		(else (turn (cons x l)))))))

    (define (one port) ; one datum , not a closing parenthesis
      (let ((x (datum port)))
	(cond ((eq? x nothing) (one port))
	      ((eof-object? x) (fail port "end of the file : a datum is missing"))
	      ((or (eq? x dot) (and (pair? x) (eq? (car x) closing))) (fail port "a datum is missing"))
	      (else x))))

    (define (sharp port) ; after #
      (let ((c (r7:peek-char port)))
	(cond
	 ((eof-object? c) (fail port "end of the file after #"))
	 ((char=? c #\() (r7:read-char port) (list->vector (read-list port #\))))
	 ((char=? c #\|) (r7:read-char port) (block-comment port) nothing)
	 ((char=? c #\;) (r7:read-char port) (one port) nothing)
	 ((char=? c #\!) (token port) nothing) ; #!fold-case , #!curly-infix ...
	 ((char=? c #\\)
	  (r7:read-char port)
	  (let* ((first (r7:read-char port)) (rest (if (delimiter? (r7:peek-char port)) "" (car (token port)))) (s (string-append (string first) rest)))
	    (cond ((= (string-length s) 1) (string-ref s 0))
		  ((assoc s names) => (lambda (p) (integer->char (cdr p))))
		  ((and (memv (string-ref s 0) '(#\x #\U #\u)) (r7:string->number (substring s 1 (string-length s)) 16)) => integer->char)
		  (else (fail port "unknown name of character:" s)))))
	 ((char=? c #\') (r7:read-char port) (list 'syntax (one port)))
	 ((char=? c #\`) (r7:read-char port) (list 'quasisyntax (one port)))
	 ((char=? c #\,) (r7:read-char port)
	  (if (eqv? (r7:peek-char port) #\@) (begin (r7:read-char port) (list 'unsyntax-splicing (one port))) (list 'unsyntax (one port))))
	 (else
	  (let ((s (car (token port))))
	    (cond ((member s '("t" "true")) #t)
		  ((member s '("f" "false")) #f)
		  ((and (string=? s "u8") (eqv? (r7:peek-char port) #\()) (r7:read-char port) (apply bytevector (read-list port #\))))
		  ((r7:string->number (string-append "#" s)))
		  (else (string->symbol (string-append "#" s))))))))) ; #%app , #:key ...

    (define (datum port) ; a datum , or (closing . character) , dot , nothing (a comment)
      (let ((c (blanks port)))
	(case c
	  ((#\() (r7:read-char port) (read-list port #\)))
	  ((#\[) (r7:read-char port) (read-list port #\]))
	  ((#\{) (r7:read-char port) (read-list port #\}))
	  ((#\) #\] #\}) (cons closing (r7:read-char port)))
	  ((#\") (r7:read-char port) (string-until port #\"))
	  ((#\') (r7:read-char port) (list 'quote (one port)))
	  ((#\`) (r7:read-char port) (list 'quasiquote (one port)))
	  ((#\,) (r7:read-char port)
	   (if (eqv? (r7:peek-char port) #\@) (begin (r7:read-char port) (list 'unquote-splicing (one port))) (list 'unquote (one port))))
	  ((#\#) (r7:read-char port) (sharp port))
	  (else (if (eof-object? c) c (atom port))))))

    (lambda port
      (let ((port (if (pair? port) (car port) (r7:current-input-port))))
	(let turn ()
	  (let ((x (datum port)))
	    (cond ((eq? x nothing) (turn))
		  ((or (eq? x dot) (and (pair? x) (eq? (car x) closing))) (fail port "unexpected character:" (if (eq? x dot) "." (cdr x))))
		  (else x))))))))

;; a datum of the converted code that Cyclone would read or keep otherwise : a flonum in a list , a symbol between | | ...
(define (r7:datum text) (r7:read (r7:open-input-string text)))
