;; test-cyclone+.scm : the operations that Scheme+ gives instead of those of Cyclone 0.36.0 , that have a defect (expander/r7rs.scm)
;; This file is part of Scheme+ for Cyclone

(import (scheme base)
	(scheme write)
	(scheme read)
	(scheme char)
	(only (srfi 1) iota)
	(Scheme+)
	(tests rackunit))

;; a flonum keeps all its digits , and is not computed before the execution with 15 digits
{x <+ 0.1}
(check-equal? {x + 0.2} (string->number "0.30000000000000004"))
(check-equal? {1 / 3.0} (/ (inexact 1) (inexact 3)))
(check-equal? (number->string 0.30000000000000004) "0.30000000000000004")

;; the division , with one , two or more arguments , called or passed as a value
(check-equal? (list (/ 4.0) (/ 12 2 3) (/ 8.0 2.0 2.0) (/ 6 3)) '(0.25 2 2.0 2))
(check-equal? (list (apply / '(12 2 3)) (map / '(1.0 2.0))) '(2 (1.0 0.5)))

;; the integers of more than 30 bits
{big <+ 12345678901234567890}
(define v (vector 'a 'b 'c 'd 'e 'f 'g))
(check-equal? (/ (* 2147483648 10) 3) (/ 21474836480.0 3.0))
(check-equal? (vector-ref v (quotient (* 2147483646 4) 2147483647)) 'd)
(check-equal? (vector-ref v (quotient big big)) 'b)
(check-equal? (vector-ref v (modulo big 7)) 'b)
(check-equal? (list (floor-quotient (- big) 7) (quotient (- big) 7) (floor-remainder (- big) 7) (remainder (- big) 7))
	      '(-1763668414462081128 -1763668414462081127 6 -1))
(check-equal? (list (quotient -7 2) (floor-quotient -7 2) (modulo -7 2) (remainder -7 2) (modulo 7 -2)) '(-3 -4 1 -1 -1))
(check-equal? (list (even? big) (odd? {big + 1}) (even? -3) (odd? 5.0)) '(#t #t #f #t))
(check-exn exn:fail? (lambda () (quotient 1 0)))
(check-exn exn:fail? (lambda () (exact 0.5))) ; no exact rational number

;; a big vector is filled
{w <+ (make-vector 200000 0)}
(check-equal? (list {w[0]} {w[199999]} (vector-length w)) '(0 0 200000))
{w[199999] <- 'end}
(check-equal? (vector-ref (vector-copy w 199998) 1) 'end)

;; a primitive of the compiler passed as an argument , or returned
(define (apply-op op a) (op a))
(check-equal? (list (apply-op - 3) (apply-op car '(1 2))) '(-3 1))
(define (times) *)
(check-equal? ((times) 2 3) 6)
(check-equal? (eq? (times) *) #t)

;; procedure? of a dotted list
(check-equal? (map procedure? (list '(a . b) '(procedure a b) car (lambda (x) x) 'car)) '(#f #f #t #t #f))

;; the characters that are not ASCII , with peek-char and read-char
(define (read-all port) (let loop ((l '())) (let ((c (peek-char port))) (if (eof-object? c) (list->string (reverse l)) (loop (cons (read-char port) l))))))
(define text (apply string-append (map (lambda (i) "é·ₖ x") (iota 600))))
(check-equal? (string=? (read-all (open-input-string text)) text) #t)
(check-equal? (char-whitespace? (integer->char 12)) #t)

;; the macros are hygienic
(define-syntax swap! (syntax-rules () ((_ a b) (let ((tmp a)) (set! a b) (set! b tmp)))))
(check-equal? (let ((tmp 1) (other 2)) (swap! tmp other) (list tmp other)) '(2 1))

;; dynamic-wind and the continuations
(check-equal? (let ((trace '()))
		(call/cc (lambda (k) (dynamic-wind (lambda () (set! trace (cons 'in trace))) (lambda () (k 1)) (lambda () (set! trace (cons 'out trace))))))
		(reverse trace))
	      '(in out))

;; the opposite of 0.0
(check-equal? (map (lambda (x) (number->string (- x))) '(0.0 5 -2.5)) '("-0.0" "-5" "2.5"))

(tests-report "test-cyclone")
