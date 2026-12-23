;; evaluator.scm
;; Cyclone version , written for Scheme+ for Cyclone
;;
;; A small evaluator of the code written by the expander (expander.scm) , without macro : quote , if , lambda , set! , define , begin ,
;; let , let* , letrec , letrec* , cond , case , and , or , do. It runs the procedures of the macros made by er-macro-transformer :
;; the eval of Cyclone does not know the procedures of a compiled library , nor all the forms. An expression becomes a procedure of
;; one argument , the frame #(outer frame , value ...).
;; The global variables are in x:globals : symbol -> cell (symbol . value) ; the compiled ones are registered by x:register!.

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


(define x:globals (r7:make-hash-table eq?))
(define x:absent (list 'absent))
(define (x:cell s)
  (or (r7:table-ref x:globals s)
      (let ((c (cons s x:absent))) (r7:hash-table-set! x:globals s c) c)))
(define (x:register! s value) (set-cdr! (x:cell s) value))
(define (x:defined? s) (let ((c (r7:table-ref x:globals s))) (and c (not (eq? (cdr c) x:absent)))))
(define (x:global-value s) (x:cell-value (x:cell s)))
(define (x:cell-value c)
  (let ((v (cdr c)))
    (cond ((eq? v x:absent) (r7:error "not defined:" (car c)))
	  ((x:variable? v) ((vector-ref v 1))) ; a variable assigned by the compiled code : its value now
	  (else v))))
(define x:variable-mark (list 'variable))
(define (x:variable? v) (and (vector? v) (= (vector-length v) 2) (eq? (vector-ref v 0) x:variable-mark)))
(define (x:register-variable! s getter) (x:register! s (vector x:variable-mark getter)))

(define (x:eval code) ((x:compile code '()) #f))

;; scope : a list of frames , a frame is a pair (names) whose list of names can grow ; the variable i of a frame is its element i+1
(define (x:position name names) (let turn ((l names) (i 1)) (cond ((null? l) #f) ((eq? (car l) name) i) (else (turn (cdr l) (+ i 1))))))
(define (x:compile-reference name scope)
  (let turn ((s scope) (depth 0))
    (if (null? s)
	(let ((c (x:cell name)))
	  (lambda (f) (let ((v (cdr c))) (if (or (eq? v x:absent) (vector? v)) (x:cell-value c) v))))
	(let ((i (x:position name (car s))))
	  (cond ((not i) (turn (cdr s) (+ depth 1)))
		((= depth 0) (lambda (f) (vector-ref f i)))
		((= depth 1) (lambda (f) (vector-ref (vector-ref f 0) i)))
		((= depth 2) (lambda (f) (vector-ref (vector-ref (vector-ref f 0) 0) i)))
		(else (lambda (f) (let up ((f f) (k depth)) (if (= k 0) (vector-ref f i) (up (vector-ref f 0) (- k 1)))))))))))
(define (x:compile-assignment name scope value)
  (let turn ((s scope) (depth 0))
    (if (null? s)
	(let ((c (x:cell name))) (lambda (f) (set-cdr! c (value f))))
	(let ((i (x:position name (car s))))
	  (if (not i)
	      (turn (cdr s) (+ depth 1))
	      (lambda (f) (let ((v (value f))) (let up ((f f) (k depth)) (if (= k 0) (vector-set! f i v) (up (vector-ref f 0) (- k 1)))))))))))

(define (x:compile x scope)
  (cond ((symbol? x) (x:compile-reference x scope))
	((not (pair? x)) (lambda (f) x))
	(else
	 (case (car x)
	   ((quote) (let ((v (cadr x))) (lambda (f) v)))
	   ((if)
	    (let ((test (x:compile (cadr x) scope)) (a (x:compile (caddr x) scope)) (b (if (pair? (cdddr x)) (x:compile (cadddr x) scope) (lambda (f) (r7:unspecified)))))
	      (lambda (f) (if (test f) (a f) (b f)))))
	   ((lambda) (x:compile-lambda (cadr x) (cddr x) scope))
	   ((set!) (x:compile-assignment (cadr x) scope (x:compile (caddr x) scope)))
	   ((define) ; the ones of a body are written as set! by x:compile-body
	    (let* ((head (cadr x)) (name (if (pair? head) (car head) head))
		   (value (if (pair? head) (x:compile-lambda (cdr head) (cddr x) scope) (x:compile (caddr x) scope))) (c (x:cell name)))
	      (lambda (f) (set-cdr! c (value f)))))
	   ((begin) (x:compile-sequence (cdr x) scope))
	   ((let)
	    (if (symbol? (cadr x))
		(let ((name (cadr x)) (bs (caddr x)))
		  (x:compile (cons (list 'letrec (list (list name (cons 'lambda (cons (map car bs) (cdddr x))))) name) (map cadr bs)) scope))
		(let* ((bs (cadr x)) (inits (map (lambda (b) (x:compile (cadr b) scope)) bs)) (n (length bs)))
		  (x:compile-body (map car bs) (cddr x) scope
		    (lambda (size body)
		      (lambda (f)
			(let ((v (make-vector (size) #f)))
			  (vector-set! v 0 f)
			  (let turn ((l inits) (i 1)) (if (pair? l) (begin (vector-set! v i ((car l) f)) (turn (cdr l) (+ i 1)))))
			  (body v))))))))
	   ((let*)
	    (let ((bs (cadr x)))
	      (x:compile (if (or (null? bs) (null? (cdr bs))) (cons 'let (cdr x)) (list 'let (list (car bs)) (cons 'let* (cons (cdr bs) (cddr x))))) scope)))
	   ((letrec letrec*)
	    (x:compile (cons 'let (cons '() (append (map (lambda (b) (list 'define (car b) (cadr b))) (cadr x)) (list (cons 'let (cons '() (cddr x))))))) scope))
	   ((and)
	    (cond ((null? (cdr x)) (lambda (f) #t))
		  ((null? (cddr x)) (x:compile (cadr x) scope))
		  (else (let ((a (x:compile (cadr x) scope)) (b (x:compile (cons 'and (cddr x)) scope))) (lambda (f) (if (a f) (b f) #f))))))
	   ((or)
	    (cond ((null? (cdr x)) (lambda (f) #f))
		  ((null? (cddr x)) (x:compile (cadr x) scope))
		  (else (let ((a (x:compile (cadr x) scope)) (b (x:compile (cons 'or (cddr x)) scope))) (lambda (f) (let ((v (a f))) (if v v (b f))))))))
	   ((cond)
	    (if (null? (cdr x))
		(lambda (f) (r7:unspecified))
		(let ((c (cadr x)) (others (x:compile (cons 'cond (cddr x)) scope)))
		  (cond ((eq? (car c) 'else) (x:compile-sequence (cdr c) scope))
			((null? (cdr c)) (let ((a (x:compile (car c) scope))) (lambda (f) (let ((v (a f))) (if v v (others f))))))
			((eq? (cadr c) '=>)
			 (let ((a (x:compile (car c) scope)) (b (x:compile (caddr c) scope))) (lambda (f) (let ((v (a f))) (if v ((b f) v) (others f))))))
			(else (let ((a (x:compile (car c) scope)) (b (x:compile-sequence (cdr c) scope))) (lambda (f) (if (a f) (b f) (others f)))))))))
	   ((case)
	    (let ((key (x:compile (cadr x) scope))
		  (clauses (map (lambda (c)
				  (cons (car c) (if (and (pair? (cdr c)) (eq? (cadr c) '=>))
						    (let ((g (x:compile (caddr c) scope))) (lambda (f k) ((g f) k)))
						    (let ((g (x:compile-sequence (cdr c) scope))) (lambda (f k) (g f))))))
				(cddr x))))
	      (lambda (f)
		(let ((k (key f)))
		  (let turn ((l clauses))
		    (cond ((null? l) (r7:unspecified)) ((or (eq? (caar l) 'else) (memv k (caar l))) ((cdar l) f k)) (else (turn (cdr l)))))))))
	   ((do)
	    (let ((name (r7:gensym "do")) (specs (cadr x)) (end (caddr x)))
	      (x:compile (list 'let name (map (lambda (s) (list (car s) (cadr s))) specs)
			       (list 'if (car end) (if (null? (cdr end)) '(r7:unspecified) (cons 'begin (cdr end)))
				     (cons 'begin (append (cdddr x) (list (cons name (map (lambda (s) (if (pair? (cddr s)) (caddr s) (car s))) specs)))))))
			 scope)))
	   (else
	    (let ((p (x:compile (car x) scope)) (args (map (lambda (e) (x:compile e scope)) (cdr x))))
	      (case (length args)
		((0) (lambda (f) ((p f))))
		((1) (let ((a (car args))) (lambda (f) ((p f) (a f)))))
		((2) (let ((a (car args)) (b (cadr args))) (lambda (f) ((p f) (a f) (b f)))))
		((3) (let ((a (car args)) (b (cadr args)) (c (caddr args))) (lambda (f) ((p f) (a f) (b f) (c f)))))
		(else (lambda (f) (apply (p f) (map (lambda (a) (a f)) args)))))))))))

(define (x:compile-sequence forms scope)
  (cond ((null? forms) (lambda (f) (r7:unspecified)))
	((null? (cdr forms)) (x:compile (car forms) scope))
	(else (let ((a (x:compile (car forms) scope)) (b (x:compile-sequence (cdr forms) scope))) (lambda (f) (a f) (b f))))))

;; a new frame with the variables names and the ones defined in the body ; receiver gets a procedure that gives the size of the frame
(define (x:compile-body names forms scope receiver)
  (define (defined-name d) (if (pair? (cadr d)) (caadr d) (cadr d)))
  (let* ((definition? (lambda (d) (and (pair? d) (eq? (car d) 'define))))
	 (all (append names (map defined-name (r7:filter definition? forms))))
	 (body (x:compile-sequence
		(map (lambda (d) (if (definition? d) (list 'set! (defined-name d) (if (pair? (cadr d)) (cons 'lambda (cons (cdadr d) (cddr d))) (caddr d))) d)) forms)
		(cons all scope)))
	 (n (+ 1 (length all))))
    (receiver (lambda () n) body)))

(define (x:compile-lambda params forms scope)
  (let* ((names (let flat ((p params)) (cond ((pair? p) (cons (car p) (flat (cdr p)))) ((null? p) '()) (else (list p)))))
	 (required (let count ((p params) (n 0)) (if (pair? p) (count (cdr p) (+ n 1)) n))) (rest? (not (list? params))))
    (x:compile-body names forms scope
      (lambda (size body)
	(let ((size (size)))
	  (cond
	   (rest?
	    (lambda (f)
	      (lambda args
		(let ((v (make-vector size #f)))
		  (vector-set! v 0 f)
		  (let turn ((l args) (i 1))
		    (cond ((> i required) (vector-set! v i l)) ((null? l) (r7:error "a procedure needs more arguments:" args)) (else (vector-set! v i (car l)) (turn (cdr l) (+ i 1)))))
		  (body v)))))
	   ((= required 0) (lambda (f) (lambda () (let ((v (make-vector size #f))) (vector-set! v 0 f) (body v)))))
	   ((= required 1) (lambda (f) (lambda (a) (let ((v (make-vector size #f))) (vector-set! v 0 f) (vector-set! v 1 a) (body v)))))
	   ((= required 2) (lambda (f) (lambda (a b) (let ((v (make-vector size #f))) (vector-set! v 0 f) (vector-set! v 1 a) (vector-set! v 2 b) (body v)))))
	   ((= required 3)
	    (lambda (f) (lambda (a b c) (let ((v (make-vector size #f))) (vector-set! v 0 f) (vector-set! v 1 a) (vector-set! v 2 b) (vector-set! v 3 c) (body v)))))
	   (else
	    (lambda (f)
	      (lambda args
		(if (not (= (length args) required)) (r7:error "a procedure is called with a wrong number of arguments:" args))
		(let ((v (make-vector size #f)))
		  (vector-set! v 0 f)
		  (let turn ((l args) (i 1)) (if (pair? l) (begin (vector-set! v i (car l)) (turn (cdr l) (+ i 1)))))
		  (body v)))))))))))
