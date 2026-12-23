;; Translated from Scheme+ for s7 (factorial.sld) for Cyclone.
;; Translated from Scheme+ for Gauche (factorial.sld) for s7.
;; Translated from Scheme+ for CHICKEN (factorial.scm) for MIT Scheme.
;; Translated from Scheme+ for Racket (factorial.rkt) for Guile.

(define-library (Scheme+ factorial)

  (import
	(scheme base)
	(scheme case-lambda)
	(scheme char)
	(scheme complex)
	(scheme cxr)
	(scheme eval)
	(scheme file)
	(scheme inexact)
	(scheme lazy)
	(scheme process-context)
	(scheme read)
	(scheme write)
	(Scheme+ cyclone-compat))

  (export
	!)

  (begin



  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

  ) ; end begin
) ; end library
