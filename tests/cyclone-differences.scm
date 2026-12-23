;; cyclone-differences.scm : the known differences of Cyclone in the tests of Scheme+ (with Racket , the reference)
;; Each entry is (reason form expected actual) , the texts that (tests rackunit) writes for a failed check. A failed check
;; equal to an entry is counted as a known difference of Cyclone , not as a failure ; a check that fails with another value is a
;; failure.
;; This file is part of Scheme+ for Cyclone

;; (sin 0) is 0.0 in Cyclone , 0 in Racket
(exact-result-of-sin
 "(* (+ 3 1) (- (* 2 (+ 2 1)) (sin 0)))"
 "24"
 "24.0")
(exact-result-of-sin
 "(p28-generic -4.0 0)"
 "(0 0.0+2.0i 2)"
 "(0.0 0.0+2.0i 2.0)")

;; the assignment of a variable that is defined nowhere is not an error for Cyclone (curly-infix2prefix4cyclone gives a warning)
(assignment-of-an-undefined-variable
 "((lambda () (:=> p30-new 1)))"
 "an-error"
 "no-error")
