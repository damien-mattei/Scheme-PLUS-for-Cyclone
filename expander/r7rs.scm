;; r7rs.scm
;; Cyclone version , written for Scheme+ for Cyclone (from expander/r7rs.scm of Scheme+ for s7)
;;
;; The procedures of R7RS , and of SRFI 1 , 13 , 69 , that Cyclone does not have or that do not follow the standard : a name x of
;; the program is written r7:x by the expander when r7:x is defined here , and x itself when it is not. This file is a part of the
;; library (lib r7rs) , compiled by Cyclone (make) : no local variable has here the name of a procedure or a form of Cyclone , its
;; macros are not hygienic.
;;
;; - flonums : Cyclone writes them with 15 digits , in the constants of a program too (r7:real reads all the digits) ;
;; - call/cc and dynamic-wind : an exit by a continuation does not run the thunk after of Cyclone ;
;; - errors : an error of Cyclone is a list or a string , here an object with a message and irritants ;
;; - ports : a string read is a record (position , line , column , characters given back).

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


;; a name of R7RS or of an SRFI -> the name of Cyclone (expander.scm) , when r7:name is not defined here
(define r7:aliases '((map-in-order . map) (first . car) (second . cadr) (third . caddr) (append! . append) (reverse! . reverse) (char-foldcase . char-downcase)))


;; ---------- in C

(define-c r7:real ; the flonum written in the string , with all its digits , or #f
  "(void *data, int argc, closure _, object k, object s)"
  " char *e; double n; Cyc_check_str(data, s); n = strtod(string_str(s), &e);
    if (e == string_str(s) || *e) { return_closcall1(data, k, boolean_f); }
    else { make_double(d, n); return_closcall1(data, k, &d); } ")
(define-c r7:shortest ; the text of a finite flonum with the smallest number of digits (15 , 16 or 17) that gives it back
  "(void *data, int argc, closure _, object k, object x)"
  " char b[40]; int p; double v = double_value(x);
    for (p = 15; p < 18; p++) { snprintf(b, 40, \"%.*e\", p - 1, v); if (strtod(b, NULL) == v) break; }
    make_utf8_string(data, s, b); return_closcall1(data, k, &s); ")
(define-c r7:address ; a fixnum for a symbol , never moved by the garbage collector
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, obj_int2obj((((unsigned long)x) >> 4) & 0x3FFFFFF)); "
  "(void *data, object ptr, object x)"
  " return obj_int2obj((((unsigned long)x) >> 4) & 0x3FFFFFF); ")
;; the division , computed when the program runs : the compiler would write (/ 1 3) with 15 digits. The division of big integers of
;; Cyclone 0.36.0 is truncated : (/ 21474836480 3) is 7158278826 (a small integer has 30 bits) ; r7:div gives the exact quotient , or a flonum
(define-c r7:div ; with two arguments
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c;
 if ((((is_object_type(x) && type_of(x) == bignum_tag) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) || (obj_is_int(x) && (is_object_type(y) && type_of(y) == bignum_tag) && x != obj_int2obj(0))) && y != obj_int2obj(0)) {
      mp_int a, b, q, r; object res;
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (mp_iszero(&r)) { if (mp_count_bits(&q) <= 29) { res = obj_int2obj((int) mp_get_double(&q)); } else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&q, &bignum_value(bn))); res = bn; } }
      else { assign_double(&c, mp_get_double(&a) / mp_get_double(&b)); res = &c; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return_closcall1(data, k, res); }
    return_closcall1(data, k, Cyc_fast_div(data, &c, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if ((((is_object_type(x) && type_of(x) == bignum_tag) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) || (obj_is_int(x) && (is_object_type(y) && type_of(y) == bignum_tag) && x != obj_int2obj(0))) && y != obj_int2obj(0)) {
      mp_int a, b, q, r; object res;
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (mp_iszero(&r)) { if (mp_count_bits(&q) <= 29) { res = obj_int2obj((int) mp_get_double(&q)); } else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&q, &bignum_value(bn))); res = bn; } }
      else { assign_double(ptr, mp_get_double(&a) / mp_get_double(&b)); res = ptr; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return res; }
    return Cyc_fast_div(data, ptr, x, y); ")

;; the integer divisions : with a big integer , those of Cyclone 0.36.0 give a big integer even if the result is small : it is not an index
;; for vector-ref ; and floor-quotient of a negative big integer is wrong. A small integer has 30 bits
(define-c r7:quotient
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c;
    if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a / b; return_closcall1(data, k, obj_int2obj(z)); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (mp_count_bits(&q) <= 29) { res = obj_int2obj((int) mp_get_double(&q)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&q, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return_closcall1(data, k, res); }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = trunc(a / b);
      assign_double(&c, z); return_closcall1(data, k, &c); } "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a / b; return obj_int2obj(z); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (mp_count_bits(&q) <= 29) { res = obj_int2obj((int) mp_get_double(&q)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&q, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return res; }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = trunc(a / b);
      assign_double(ptr, z); return ptr; } ")
(define-c r7:remainder
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c;
    if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a % b; return_closcall1(data, k, obj_int2obj(z)); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (mp_count_bits(&r) <= 29) { res = obj_int2obj((int) mp_get_double(&r)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&r, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return_closcall1(data, k, res); }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = fmod(a, b);
      assign_double(&c, z); return_closcall1(data, k, &c); } "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a % b; return obj_int2obj(z); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (mp_count_bits(&r) <= 29) { res = obj_int2obj((int) mp_get_double(&r)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&r, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return res; }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = fmod(a, b);
      assign_double(ptr, z); return ptr; } ")
(define-c r7:modulo
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c;
    if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a % b; if (z != 0 && (z < 0) != (b < 0)) z += b; return_closcall1(data, k, obj_int2obj(z)); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (!mp_iszero(&r) && (mp_isneg(&r) != mp_isneg(&b))) { BIGNUM_CALL(mp_add(&r, &b, &r)); }
      if (mp_count_bits(&r) <= 29) { res = obj_int2obj((int) mp_get_double(&r)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&r, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return_closcall1(data, k, res); }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = fmod(a, b); if (z != 0.0 && (z < 0.0) != (b < 0.0)) z += b;
      assign_double(&c, z); return_closcall1(data, k, &c); } "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a % b; if (z != 0 && (z < 0) != (b < 0)) z += b; return obj_int2obj(z); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (!mp_iszero(&r) && (mp_isneg(&r) != mp_isneg(&b))) { BIGNUM_CALL(mp_add(&r, &b, &r)); }
      if (mp_count_bits(&r) <= 29) { res = obj_int2obj((int) mp_get_double(&r)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&r, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return res; }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = fmod(a, b); if (z != 0.0 && (z < 0.0) != (b < 0.0)) z += b;
      assign_double(ptr, z); return ptr; } ")
(define-c r7:floor-quotient
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c;
    if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a / b; if (a % b != 0 && (a < 0) != (b < 0)) z--; return_closcall1(data, k, obj_int2obj(z)); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (!mp_iszero(&r) && (mp_isneg(&r) != mp_isneg(&b))) { BIGNUM_CALL(mp_sub_d(&q, 1, &q)); }
      if (mp_count_bits(&q) <= 29) { res = obj_int2obj((int) mp_get_double(&q)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&q, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return_closcall1(data, k, res); }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = floor(a / b);
      assign_double(&c, z); return_closcall1(data, k, &c); } "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y) && (obj_obj2int(y) > 0 || obj_obj2int(y) < -1)) {
      int a = obj_obj2int(x), b = obj_obj2int(y); int z = a / b; if (a % b != 0 && (a < 0) != (b < 0)) z--; return obj_int2obj(z); }
    if ((obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)) && (obj_is_int(y) || (is_object_type(y) && type_of(y) == bignum_tag))) {
      mp_int a, b, q, r; object res;
      if (y == obj_int2obj(0)) Cyc_rt_raise_msg(data, \"Divide by zero\");
      BIGNUM_CALL(mp_init_multi(&a, &b, &q, &r, NULL));
      if (obj_is_int(x)) { Cyc_int2bignum(obj_obj2int(x), &a); } else { BIGNUM_CALL(mp_copy(&bignum_value(x), &a)); }
      if (obj_is_int(y)) { Cyc_int2bignum(obj_obj2int(y), &b); } else { BIGNUM_CALL(mp_copy(&bignum_value(y), &b)); }
      BIGNUM_CALL(mp_div(&a, &b, &q, &r));
      if (!mp_iszero(&r) && (mp_isneg(&r) != mp_isneg(&b))) { BIGNUM_CALL(mp_sub_d(&q, 1, &q)); }
      if (mp_count_bits(&q) <= 29) { res = obj_int2obj((int) mp_get_double(&q)); }
      else { alloc_bignum(data, bn); BIGNUM_CALL(mp_copy(&q, &bignum_value(bn))); res = bn; }
      mp_clear_multi(&a, &b, &q, &r, NULL);
      return res; }
    { double a, b, z; Cyc_check_num(data, x); Cyc_check_num(data, y);
      a = obj_is_int(x) ? (double) obj_obj2int(x) : type_of(x) == bignum_tag ? mp_get_double(&bignum_value(x)) : double_value(x);
      b = obj_is_int(y) ? (double) obj_obj2int(y) : type_of(y) == bignum_tag ? mp_get_double(&bignum_value(y)) : double_value(y);
      if (b == 0.0) Cyc_rt_raise_msg(data, \"Divide by zero\");
      z = floor(a / b);
      assign_double(ptr, z); return ptr; } ")
(define-c r7:even?
  "(void *data, int argc, closure _, object k, object x)"
  " if (obj_is_int(x)) { return_closcall1(data, k, make_boolean((obj_obj2int(x) & 1) == 0)); }
    if (is_object_type(x) && type_of(x) == bignum_tag) { return_closcall1(data, k, make_boolean((mp_isodd(&bignum_value(x)) ? 1 : 0) == 0)); }
    Cyc_check_num(data, x); return_closcall1(data, k, make_boolean(fabs(fmod(double_value(x), 2.0)) == 0.0)); "
  "(void *data, object ptr, object x)"
  " if (obj_is_int(x)) { return make_boolean((obj_obj2int(x) & 1) == 0); }
    if (is_object_type(x) && type_of(x) == bignum_tag) { return make_boolean((mp_isodd(&bignum_value(x)) ? 1 : 0) == 0); }
    Cyc_check_num(data, x); return make_boolean(fabs(fmod(double_value(x), 2.0)) == 0.0); ")
(define-c r7:odd?
  "(void *data, int argc, closure _, object k, object x)"
  " if (obj_is_int(x)) { return_closcall1(data, k, make_boolean((obj_obj2int(x) & 1) == 1)); }
    if (is_object_type(x) && type_of(x) == bignum_tag) { return_closcall1(data, k, make_boolean((mp_isodd(&bignum_value(x)) ? 1 : 0) == 1)); }
    Cyc_check_num(data, x); return_closcall1(data, k, make_boolean(fabs(fmod(double_value(x), 2.0)) == 1.0)); "
  "(void *data, object ptr, object x)"
  " if (obj_is_int(x)) { return make_boolean((obj_obj2int(x) & 1) == 1); }
    if (is_object_type(x) && type_of(x) == bignum_tag) { return make_boolean((mp_isodd(&bignum_value(x)) ? 1 : 0) == 1); }
    Cyc_check_num(data, x); return make_boolean(fabs(fmod(double_value(x), 2.0)) == 1.0); ")
(define-c r7:record? ; a vector whose element 0 is the marker of the records of Cyclone (vector? is false for it)
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, Cyc_is_record(x)); "
  "(void *data, object ptr, object x)"
  " return Cyc_is_record(x); ")
(define-c r7:procedure? ; procedure? of Cyclone 0.36.0 is an error for a dotted list , and true for the list (procedure a b)
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, make_boolean(is_object_type(x) && (type_of(x) == macro_tag || type_of(x) == closure0_tag || type_of(x) == closure1_tag || type_of(x) == closureN_tag || type_of(x) == primitive_tag))); "
  "(void *data, object ptr, object x)"
  " return make_boolean(is_object_type(x) && (type_of(x) == macro_tag || type_of(x) == closure0_tag || type_of(x) == closure1_tag || type_of(x) == closureN_tag || type_of(x) == primitive_tag)); ")
(define-c r7:flonum?
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, make_boolean(is_object_type(x) && type_of(x) == double_tag)); "
  "(void *data, object ptr, object x)"
  " return make_boolean(is_object_type(x) && type_of(x) == double_tag); ")
(define-c r7:exact-integer?
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, make_boolean(obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag))); "
  "(void *data, object ptr, object x)"
  " return make_boolean(obj_is_int(x) || (is_object_type(x) && type_of(x) == bignum_tag)); ")
(define-c r7:complex-number? ; a number that is not real
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, make_boolean(is_object_type(x) && type_of(x) == complex_num_tag)); "
  "(void *data, object ptr, object x)"
  " return make_boolean(is_object_type(x) && type_of(x) == complex_num_tag); ")
(define-c r7:negative-zero?
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, make_boolean(double_value(x) == 0.0 && signbit(double_value(x)))); ")
(define-c r7:round-flonum ; to the nearest even , -0.0 kept
  "(void *data, int argc, closure _, object k, object x)"
  " make_double(d, nearbyint(double_value(x))); return_closcall1(data, k, &d); ")
(define-c r7:add-system-handler
  "(void *data, int argc, closure _, object k, object h)"
  " gc_thread_data *thd = (gc_thread_data *)data; make_pair(c, h, thd->exception_handler_stack);
    thd->exception_handler_stack = &c; return_closcall1(data, k, &c); ")


;; ---------- records : #(marker type field ...) ; the type is a record too , of type #f : #(marker #f name (field ...))

(define r7:marker (make-record-marker))
(define (r7:make-rtd name fields) (vector r7:marker #f name fields))
(define (r7:rtd? x) (and (r7:record? x) (not (vector-ref x 1))))
(define (r7:record-rtd x) (and (r7:record? x) (r7:rtd? (vector-ref x 1)) (vector-ref x 1)))
(define (r7:rtd-name rtd) (vector-ref rtd 2))
(define (r7:rtd-field-names rtd) (vector-ref rtd 3))
(define (r7:record-is? x rtd) (and (r7:record? x) (eq? (vector-ref x 1) rtd)))
(define (r7:wrong-record who x) (r7:error (string-append (symbol->string who) ": the argument is not a record of this type") x))
(define (r7:field-index rtd field)
  (let turn ((l (r7:rtd-field-names rtd)) (i 2))
    (cond ((null? l) (r7:error "record: unknown field" field)) ((eq? (car l) field) i) (else (turn (cdr l) (+ i 1))))))
(define (r7:rtd-accessor rtd field)
  (let ((i (r7:field-index rtd field))) (lambda (x) (if (r7:record-is? x rtd) (vector-ref x i) (r7:wrong-record field x)))))
(define (r7:rtd-mutator rtd field)
  (let ((i (r7:field-index rtd field))) (lambda (x v) (if (r7:record-is? x rtd) (vector-set! x i v) (r7:wrong-record field x)))))


;; ---------- the continuations and dynamic-wind : r7:winds is the list of the (before . after) entered , the innermost first

(define r7:winds '())
(define (r7:rewind! target) ; leaves and enters the winds , up to target
  (if (not (eq? r7:winds target))
      (let ((n (length r7:winds)) (m (length target)))
	(define (common a b na nb)
	  (cond ((> na nb) (common (cdr a) b (- na 1) nb)) ((< na nb) (common a (cdr b) na (- nb 1))) ((eq? a b) a) (else (common (cdr a) (cdr b) (- na 1) (- nb 1)))))
	(let ((base (common r7:winds target n m)))
	  (let leave () (if (not (eq? r7:winds base)) (let ((w (car r7:winds))) (set! r7:winds (cdr r7:winds)) ((cdr w)) (leave))))
	  (let enter ((l target)) (if (not (eq? l base)) (begin (enter (cdr l)) ((caar l)) (set! r7:winds l))))))))
(define (r7:call/cc f)
  (let ((winds r7:winds))
    (call/cc (lambda (k)
	       (f (lambda results
		    (if (not (eq? r7:winds winds)) (r7:rewind! winds))
		    (if (and (pair? results) (null? (cdr results))) (k (car results)) (k (apply values results)))))))))
(define r7:call-with-current-continuation r7:call/cc)
(define (r7:call-with-exit f) ; for return , break and continue : the continuation only goes out
  (let ((winds r7:winds))
    (call/cc (lambda (k) (f (lambda (x . more) (if (not (eq? r7:winds winds)) (r7:rewind! winds)) (if (null? more) (k x) (k (apply values x more)))))))))
(define (r7:dynamic-wind before thunk after)
  (before)
  (set! r7:winds (cons (cons before after) r7:winds))
  (call-with-values thunk
    (lambda results
      (set! r7:winds (cdr r7:winds))
      (after)
      (if (and (pair? results) (null? (cdr results))) (car results) (apply values results)))))


;; ---------- parameters , promises

(define r7:parameter-cells '()) ; ((parameter value . converter) ...)
(define (r7:make-parameter init . converter)
  (let* ((convert (if (pair? converter) (car converter) #f))
	 (cell (cons (if convert (convert init) init) convert))
	 (parameter (lambda () (car cell))))
    (set! r7:parameter-cells (cons (cons parameter cell) r7:parameter-cells))
    parameter))
(define (r7:parameter-cell p)
  (cond ((assq p r7:parameter-cells) => cdr) (else (r7:error "parameterize: not a parameter" p))))
(define (r7:call-with-parameters parameters vals thunk)
  (let* ((cells (map r7:parameter-cell parameters)) (new (map (lambda (c v) (if (cdr c) ((cdr c) v) v)) cells vals)))
    (define (swap!) (set! new (map (lambda (c v) (let ((old (car c))) (set-car! c v) old)) cells new)))
    (r7:dynamic-wind swap! thunk swap!)))
(define r7:current-output-port (r7:make-parameter (current-output-port)))
(define r7:current-error-port (r7:make-parameter (current-error-port)))
(define r7:current-input-port (r7:make-parameter (current-input-port)))

(define r7:promise-type (r7:make-rtd 'promise '(state)))
(define (r7:promise done? value) (vector r7:marker r7:promise-type (cons done? value)))
(define (r7:promise? x) (r7:record-is? x r7:promise-type))
(define (r7:make-promise x) (if (r7:promise? x) x (r7:promise #t x)))
(define (r7:force p)
  (if (not (r7:promise? p))
      p
      (let turn ()
	(let ((state (vector-ref p 2)))
	  (if (car state)
	      (cdr state)
	      (let* ((q ((cdr state))) (state (vector-ref p 2)))
		(if (not (car state))
		    (let ((new (vector-ref q 2))) ; the promise q takes the place of p , without recursion
		      (set-car! state (car new))
		      (set-cdr! state (cdr new))
		      (vector-set! q 2 state)))
		(turn)))))))


;; ---------- errors : the object raised by error , or made from an error of Cyclone , has a message and irritants

(define r7:error-type (r7:make-rtd 'error-object '(type message irritants)))
(define (r7:make-error-object type message irritants) (vector r7:marker r7:error-type type message irritants))
(define (r7:error-object? x) (r7:record-is? x r7:error-type))
(define (r7:error-object-message e) (vector-ref e 3))
(define (r7:error-object-irritants e) (vector-ref e 4))
(define (r7:read-error? e) (and (r7:error-object? e) (eq? (vector-ref e 2) 'read-error)))
(define (r7:file-error? e) (and (r7:error-object? e) (eq? (vector-ref e 2) 'file-error)))

(define (r7:error-text e)
  (let ((p (open-output-string)))
    (r7:display (r7:error-object-message e) p)
    (for-each (lambda (x) (r7:display " " p) (r7:write x p)) (r7:error-object-irritants e))
    (get-output-string p)))

(define r7:handlers '()) ; the handlers of with-exception-handler , the innermost first
(define (r7:call-with-handlers handlers thunk)
  (let ((outer r7:handlers))
    (r7:dynamic-wind (lambda () (set! r7:handlers handlers)) thunk (lambda () (set! r7:handlers outer)))))
(define (r7:with-exception-handler handler thunk) (r7:call-with-handlers (cons handler r7:handlers) thunk))
(define (r7:raise-continuable obj)
  (if (pair? r7:handlers)
      (let ((handler (car r7:handlers))) (r7:call-with-handlers (cdr r7:handlers) (lambda () (handler obj))))
      (r7:uncaught obj)))
(define (r7:raise obj)
  (if (pair? r7:handlers)
      (let ((handler (car r7:handlers)))
	(r7:call-with-handlers (cdr r7:handlers)
	  (lambda () (handler obj) (r7:raise (r7:make-error-object 'error "the handler of raise has returned:" (list obj))))))
      (r7:uncaught obj)))
(define (r7:error message . irritants) (r7:raise (r7:make-error-object 'error message irritants)))
(define (r7:uncaught obj) ; the end of the program
  (flush-output-port (current-output-port))
  (let ((p (current-error-port)))
    (r7:display "error : " p)
    (if (r7:error-object? obj) (r7:display (r7:error-text obj) p) (begin (r7:display "uncaught raise: " p) (r7:write obj p)))
    (newline p)
    (flush-output-port p))
  (exit 1))

;; (guard (e clause ...) body ...) : (r7:guard thunk handler) , handler is called with the object after the exit of the body
(define (r7:guard thunk handler)
  ((call/cc
    (lambda (k)
      (let ((winds r7:winds))
	(call-with-values
	    (lambda () (r7:with-exception-handler (lambda (obj) (r7:rewind! winds) (k (lambda () (handler obj)))) thunk))
	  (lambda results (lambda () (if (and (pair? results) (null? (cdr results))) (car results) (apply values results))))))))))

;; an error of Cyclone itself : a list (message irritant ...) , or a string ; its handler calls the ones of r7:handlers
(define (r7:condition x)
  (let* ((l (if (pair? x) x (list x))) (l (if (and (pair? (car l)) (string? (caar l)) (null? (cdr l))) (car l) l)))
    (cond ((and (null? (cdr l)) (not (string? (car l)))) (car l))
	  ((string? (car l))
	   (let* ((s (car l)) (n (string-length s)))
	     (r7:make-error-object (if (r7:string-prefix? "Unable to open" s) 'file-error 'error)
				   (let trim ((n n)) (if (and (> n 0) (memv (string-ref s (- n 1)) '(#\space #\,))) (trim (- n 1)) (substring s 0 n)))
				   (cdr l))))
	  (else (r7:make-error-object 'error "error" l)))))
(r7:add-system-handler (lambda (x) (r7:raise (r7:condition (if (pair? x) (cdr x) x)))))


;; ---------- numbers

(define (r7:finite-flonum? x) (and (r7:flonum? x) (= x x) (< (abs x) (r7:real "inf"))))
;; a primitive of the compiler of Cyclone , such as car , is another object in each library : (eq? car car) is #f between two of them ,
;; r7:primitive gives always the first one
(define r7:primitives '())
(define (r7:primitive name f)
  (let ((p (assq name r7:primitives))) (if p (cdr p) (begin (set! r7:primitives (cons (cons name f) r7:primitives)) f))))

(define r7:infinity (r7:real "inf"))
(define r7:nan (r7:real "nan"))
(define (r7:round x) (if (r7:flonum? x) (r7:round-flonum x) (round x)))
(define (r7:exact x)
  (cond ((not (r7:flonum? x)) (exact x))
	((and (r7:finite-flonum? x) (= x (floor x))) (exact x))
	;; Cyclone has no exact rational number , (exact 0.5) is 1 for it
	(else (r7:error "exact: Cyclone has no exact number for (use round , floor or truncate before)" x))))
(define r7:inexact->exact r7:exact)
(define (r7:exact->inexact x) (inexact x))
(define (r7:rational? x) (and (real? x) (or (not (r7:flonum? x)) (r7:finite-flonum? x))))
(define (r7:integer? x) (or (exact-integer? x) (and (r7:finite-flonum? x) (= x (floor x)))))
(define (r7:real? x) (and (number? x) (not (r7:complex-number? x))))
(define (r7:/ x . l)
  (if (null? l) (r7:div 1 x) (let turn ((x x) (l l)) (if (null? l) x (turn (r7:div x (car l)) (cdr l))))))
(define r7:truncate-quotient r7:quotient)
(define r7:truncate-remainder r7:remainder)
(define r7:floor-remainder r7:modulo)
(define (r7:truncate/ x y) (values (r7:quotient x y) (r7:remainder x y)))
(define (r7:floor/ x y) (values (r7:floor-quotient x y) (r7:modulo x y)))
(define (r7:max x . r) (r7:extreme > x r))
(define (r7:min x . r) (r7:extreme < x r))
(define (r7:extreme better? x r)
  (let turn ((m x) (l r) (inexact? (r7:flonum? x)))
    (cond ((null? l) (if (and inexact? (not (r7:flonum? m))) (inexact m) m))
	  ((and (r7:flonum? m) (not (= m m))) m) ; +nan.0
	  ((and (r7:flonum? (car l)) (not (= (car l) (car l)))) (car l))
	  (else (turn (if (better? (car l) m) (car l) m) (cdr l) (or inexact? (r7:flonum? (car l))))))))
(define (r7:sqrt x) ; the exact root of a square , a complex number for a negative one
  (cond ((and (r7:exact-integer? x) (>= x 0))
	 (let ((r (sqrt x))) (if (r7:finite-flonum? r) (let ((e (exact (r7:round r)))) (if (= (* e e) x) e r)) r)))
	((and (r7:real? x) (< x 0)) (let ((r (r7:sqrt (- x)))) (make-rectangular 0 r)))
	(else (sqrt x))))
;; equal? of Cyclone compares two records by their fields
(define (r7:equal? a b)
  (cond ((eq? a b) #t)
	((pair? a) (and (pair? b) (r7:equal? (car a) (car b)) (r7:equal? (cdr a) (cdr b))))
	((vector? a)
	 (and (vector? b) (= (vector-length a) (vector-length b))
	      (let turn ((i (- (vector-length a) 1))) (or (< i 0) (and (r7:equal? (vector-ref a i) (vector-ref b i)) (turn (- i 1)))))))
	((r7:record? a) #f)
	(else (equal? a b))))
(define (r7:exact-integer-sqrt n)
  (let turn ((r (exact (floor (sqrt n)))))
    (cond ((> (* r r) n) (turn (- r 1)))
	  ((<= (* (+ r 1) (+ r 1)) n) (turn (+ r 1)))
	  (else (values r (- n (* r r)))))))
(define (r7:digit-value c) (and (char<=? #\0 c) (char<=? c #\9) (- (char->integer c) 48)))
(define (r7:u8-ready? . port) #t)


;; the operations on the bits of the integers (SRFI 60 , SRFI 151) , of any size , a negative one in two's complement
(define-c r7:fixnum?
  "(void *data, int argc, closure _, object k, object x)"
  " return_closcall1(data, k, make_boolean(obj_is_int(x))); "
  "(void *data, object ptr, object x)"
  " return make_boolean(obj_is_int(x)); ")
(define-c r7:fixnum-and
  "(void *data, int argc, closure _, object k, object x, object y)" " return_closcall1(data, k, obj_int2obj(obj_obj2int(x) & obj_obj2int(y))); "
  "(void *data, object ptr, object x, object y)" " return obj_int2obj(obj_obj2int(x) & obj_obj2int(y)); ")
(define-c r7:fixnum-or
  "(void *data, int argc, closure _, object k, object x, object y)" " return_closcall1(data, k, obj_int2obj(obj_obj2int(x) | obj_obj2int(y))); "
  "(void *data, object ptr, object x, object y)" " return obj_int2obj(obj_obj2int(x) | obj_obj2int(y)); ")
(define-c r7:fixnum-xor
  "(void *data, int argc, closure _, object k, object x, object y)" " return_closcall1(data, k, obj_int2obj(obj_obj2int(x) ^ obj_obj2int(y))); "
  "(void *data, object ptr, object x, object y)" " return obj_int2obj(obj_obj2int(x) ^ obj_obj2int(y)); ")
(define (r7:bitwise op neutral) ; the bits of a big integer : by parts of 24 bits
  (define (big a b)
    (if (and (r7:fixnum? a) (r7:fixnum? b)) (op a b) (+ (* 16777216 (big (r7:floor-quotient a 16777216) (r7:floor-quotient b 16777216))) (op (floor-remainder a 16777216) (floor-remainder b 16777216)))))
  (define (check x) (if (not (r7:exact-integer? x)) (r7:error "a bitwise operation: not an exact integer:" x)))
  (lambda l
    (for-each check l)
    (let turn ((acc neutral) (l l)) (if (null? l) acc (turn (big acc (car l)) (cdr l))))))
(define r7:logand (r7:bitwise r7:fixnum-and -1))
(define r7:logior (r7:bitwise r7:fixnum-or 0))
(define r7:logxor (r7:bitwise r7:fixnum-xor 0))
(define (r7:lognot x) (- -1 x))
(define (r7:ash x n) (if (< n 0) (r7:floor-quotient x (expt 2 (- n))) (* x (expt 2 n))))

;; the name of a procedure of a global variable , a symbol , or #f : the table of the global variables of Cyclone gives
;; r7:map , a.b/name , user:name
(define (r7:procedure-name p) ; the name r7:... , else the shortest name of the procedure (expt before orig-expt)
  (define (value v) (if (Cyc-cvar? v) (Cyc-get-cvar v) v))
  (define (r7? name) (let ((s (symbol->string name))) (and (> (string-length s) 3) (string=? (substring s 0 3) "r7:"))))
  (let turn ((l (append r7:primitives (Cyc-global-vars))) (found #f)) ; (name . value)
    (cond ((null? l) found)
	  ((and (pair? (car l)) (symbol? (caar l)) (eq? (value (cdar l)) p))
	   (if (or (assq (caar l) r7:primitives) (r7? (caar l)))
	       (caar l)
	       (turn (cdr l) (if (and found (<= (string-length (symbol->string found)) (string-length (symbol->string (caar l))))) found (caar l)))))
	  (else (turn (cdr l) found)))))

;; char-whitespace? of Cyclone is false for the form feed
(define (r7:char-whitespace? c)
  (let ((n (char->integer c)))
    (or (= n 32) (and (>= n 9) (<= n 13))
	(and (>= n 133) (or (memv n '(133 160 5760 8232 8233 8239 8287 12288)) (and (>= n 8192) (<= n 8202))) #t))))

;; the text of a number : a flonum with all its digits
(define (r7:flonum->text x)
  (cond ((not (= x x)) "+nan.0")
	((= x r7:infinity) "+inf.0")
	((= x (- r7:infinity)) "-inf.0")
	((= x (r7:real "0")) (if (r7:negative-zero? x) "-0.0" "0.0"))
	(else ; d.ddde[+-]dd
	 (let* ((t (r7:shortest x)) (chars (r7:string->list t)) (sign (if (char=? (car chars) #\-) "-" "")) (chars (if (char=? (car chars) #\-) (cdr chars) chars)))
	   (let turn ((l chars) (digits '()))
	     (if (char=? (car l) #\e)
		 (let* ((n (string->number (list->string (if (char=? (cadr l) #\+) (cddr l) (cdr l)))))
			(digits (let zeros ((d digits)) (if (and (pair? (cdr d)) (char=? (car d) #\0)) (zeros (cdr d)) d)))
			(k (length digits)) (text (list->string (reverse digits))))
		   (string-append
		    sign
		    (cond ((<= 0 n 20) (if (> k (+ n 1)) (string-append (substring text 0 (+ n 1)) "." (substring text (+ n 1) k))
					   (string-append text (make-string (- (+ n 1) k) #\0) ".0")))
			  ((<= -4 n -1) (string-append "0." (make-string (- (- n) 1) #\0) text))
			  (else (string-append (substring text 0 1) (if (> k 1) (string-append "." (substring text 1 k)) "") "e" (if (> n 0) "+" "") (number->string n))))))
		 (turn (cdr l) (if (char=? (car l) #\.) digits (cons (car l) digits)))))))))
(define (r7:number->string x . radix)
  (cond ((r7:flonum? x) (r7:flonum->text x))
	((r7:complex-number? x)
	 (let ((im (r7:number->string (r7:part (imag-part x)))))
	   (string-append (r7:number->string (r7:part (real-part x))) (if (memv (string-ref im 0) '(#\+ #\-)) "" "+") im "i")))
	((null? radix) (number->string x))
	((= (car radix) 10) (number->string x))
	((< x 0) (string-append "-" (apply r7:number->string (- x) radix)))
	((= x 0) "0")
	(else (let turn ((x x) (l '())) (if (= x 0) (list->string l) (turn (r7:quotient x (car radix)) (cons (string-ref "0123456789abcdefghijklmnopqrstuvwxyz" (remainder x (car radix))) l)))))))
(define (r7:part x) (if (r7:flonum? x) x (inexact x)))

;; [+-]digits[.digits][e[+-]digits] , +inf.0 , +nan.0 , a+bi , n/d , #x #b #o #d #e #i ; the words inf , nan , 0x1F are not numbers
(define (r7:string->number s . radix+)
  (let ((radix (if (pair? radix+) (car radix+) 10)) (l (r7:string->list s)))
    (cond ((null? l) #f)
	  ((and (char=? (car l) #\#) (pair? (cdr l)))
	   (let ((s (list->string (cddr l))))
	     (case (cadr l)
	       ((#\e #\E) (let ((x (r7:string->number s radix))) (and x (r7:exact x))))
	       ((#\i #\I) (let ((x (r7:string->number s radix))) (and x (inexact x))))
	       ((#\b #\B) (r7:string->number s 2))
	       ((#\o #\O) (r7:string->number s 8))
	       ((#\d #\D) (r7:string->number s 10))
	       ((#\x #\X) (r7:string->number s 16))
	       (else #f))))
	  ((not (or (memv (car l) '(#\+ #\- #\.)) (r7:digit (car l) radix))) #f)
	  (else (or (r7:list->real l radix) (r7:list->complex l radix))))))
(define (r7:digit c radix)
  (let* ((n (char->integer c)) (d (cond ((<= 48 n 57) (- n 48)) ((<= 97 n 122) (- n 87)) ((<= 65 n 90) (- n 55)) (else 99)))) (and (< d radix) d)))
(define (r7:list->real l radix)
  (let* ((sign? (memv (car l) '(#\+ #\-))) (negative? (char=? (car l) #\-)) (u (if sign? (cdr l) l)))
    (define (integer-of l) ; #f if a character is not a digit
      (and (pair? l) (let turn ((l l) (n 0)) (if (null? l) n (let ((d (r7:digit (car l) radix))) (and d (turn (cdr l) (+ (* n radix) d))))))))
    (define (decimal? l) ; digits , point , digits , exponent
      (let turn ((l l) (digits 0) (point? #f))
	(cond ((null? l) (> digits 0))
	      ((r7:digit (car l) 10) (turn (cdr l) (+ digits 1) point?))
	      ((char=? (car l) #\.) (and (not point?) (turn (cdr l) digits #t)))
	      ((memv (car l) '(#\e #\E))
	       (and (> digits 0) (let* ((e (cdr l)) (e (if (and (pair? e) (memv (car e) '(#\+ #\-))) (cdr e) e))) (and (pair? e) (r7:every1 (lambda (c) (r7:digit c 10)) e)))))
	      (else #f))))
    (cond ((null? u) #f)
	  ((and sign? (equal? u '(#\i #\n #\f #\. #\0))) (if negative? (- r7:infinity) r7:infinity))
	  ((and sign? (equal? u '(#\n #\a #\n #\. #\0))) r7:nan)
	  ((and (= radix 10) (< (length u) 9) (r7:every1 (lambda (c) (r7:digit c 10)) u)) (let ((n (integer-of u))) (if negative? (- n) n)))
	  ((integer-of u) => (lambda (n) (if negative? (- n) n)))
	  ((memv #\/ u)
	   (let turn ((l u) (a '()))
	     (if (char=? (car l) #\/)
		 (let ((n (integer-of (reverse a))) (d (integer-of (cdr l)))) (and n d (not (= d 0)) (r7:/ (if negative? (- n) n) d)))
		 (turn (cdr l) (cons (car l) a)))))
	  ((and (= radix 10) (decimal? u)) (r7:real (list->string l)))
	  (else #f))))
(define (r7:list->complex l radix) ; a+bi : the last sign that is not the one of an exponent begins the imaginary part
  (let ((back (reverse l)))
    (and (char=? (car back) #\i)
	 (let turn ((b (cdr back)) (im '()))
	   (cond ((null? b) #f)
		 ((and (memv (car b) '(#\+ #\-)) (not (and (pair? (cdr b)) (memv (cadr b) '(#\e #\E)) (pair? (cddr b)) (r7:digit (caddr b) 10))))
		  (let ((re (if (null? (cdr b)) 0 (r7:list->real (reverse (cdr b)) radix)))
			(i (if (null? im) (if (char=? (car b) #\+) 1 -1) (r7:list->real (cons (car b) im) radix))))
		    (and re i (make-rectangular re i))))
		 (else (turn (cdr b) (cons (car b) im))))))))


;; ---------- the operations of the type annotation (Scheme+/cyclone-names.sld , flo:+ , int:+ ...) : an operation of two flonums , or of
;; two small integers , is computed here , without a call of the generic operation of Cyclone , that is called for the other numbers

(define-c r7:fl+
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c; object ptr = &c; return_closcall1(data, k, Cyc_fast_sum(data, ptr, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) { assign_double(ptr, double_value(x) + double_value(y)); return ptr; }
    return Cyc_fast_sum(data, ptr, x, y); ")
(define-c r7:fl-
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c; object ptr = &c; return_closcall1(data, k, Cyc_fast_sub(data, ptr, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) { assign_double(ptr, double_value(x) - double_value(y)); return ptr; }
    return Cyc_fast_sub(data, ptr, x, y); ")
(define-c r7:fl*
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c; object ptr = &c; return_closcall1(data, k, Cyc_fast_mul(data, ptr, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) { assign_double(ptr, double_value(x) * double_value(y)); return ptr; }
    return Cyc_fast_mul(data, ptr, x, y); ")
(define-c r7:fl/
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c; object ptr = &c; return_closcall1(data, k, Cyc_fast_div(data, ptr, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) { assign_double(ptr, double_value(x) / double_value(y)); return ptr; }
    return Cyc_fast_div(data, ptr, x, y); ")
(define-c r7:fl<
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_lt_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) return make_boolean(double_value(x) < double_value(y));
    return Cyc_num_fast_lt_op(data, x, y); ")
(define-c r7:fl>
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_gt_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) return make_boolean(double_value(x) > double_value(y));
    return Cyc_num_fast_gt_op(data, x, y); ")
(define-c r7:fl<=
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_lte_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) return make_boolean(double_value(x) <= double_value(y));
    return Cyc_num_fast_lte_op(data, x, y); ")
(define-c r7:fl>=
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_gte_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) return make_boolean(double_value(x) >= double_value(y));
    return Cyc_num_fast_gte_op(data, x, y); ")
(define-c r7:fl=
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_eq_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (is_object_type(x) && type_of(x) == double_tag && is_object_type(y) && type_of(y) == double_tag) return make_boolean(double_value(x) == double_value(y));
    return Cyc_num_fast_eq_op(data, x, y); ")
(define-c r7:fx+
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c; object ptr = &c; return_closcall1(data, k, Cyc_fast_sum(data, ptr, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) { long z = (long) obj_obj2int(x) + (long) obj_obj2int(y); if (z <= CYC_FIXNUM_MAX && z >= CYC_FIXNUM_MIN) return obj_int2obj((int) z); }
    return Cyc_fast_sum(data, ptr, x, y); ")
(define-c r7:fx-
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c; object ptr = &c; return_closcall1(data, k, Cyc_fast_sub(data, ptr, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) { long z = (long) obj_obj2int(x) - (long) obj_obj2int(y); if (z <= CYC_FIXNUM_MAX && z >= CYC_FIXNUM_MIN) return obj_int2obj((int) z); }
    return Cyc_fast_sub(data, ptr, x, y); ")
(define-c r7:fx*
  "(void *data, int argc, closure _, object k, object x, object y)"
  " common_type c; object ptr = &c; return_closcall1(data, k, Cyc_fast_mul(data, ptr, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) { long z = (long) obj_obj2int(x) * (long) obj_obj2int(y); if (z <= CYC_FIXNUM_MAX && z >= CYC_FIXNUM_MIN) return obj_int2obj((int) z); }
    return Cyc_fast_mul(data, ptr, x, y); ")
(define-c r7:fx<
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_lt_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) return make_boolean(obj_obj2int(x) < obj_obj2int(y));
    return Cyc_num_fast_lt_op(data, x, y); ")
(define-c r7:fx>
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_gt_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) return make_boolean(obj_obj2int(x) > obj_obj2int(y));
    return Cyc_num_fast_gt_op(data, x, y); ")
(define-c r7:fx<=
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_lte_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) return make_boolean(obj_obj2int(x) <= obj_obj2int(y));
    return Cyc_num_fast_lte_op(data, x, y); ")
(define-c r7:fx>=
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_gte_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) return make_boolean(obj_obj2int(x) >= obj_obj2int(y));
    return Cyc_num_fast_gte_op(data, x, y); ")
(define-c r7:fx=
  "(void *data, int argc, closure _, object k, object x, object y)"
  " return_closcall1(data, k, Cyc_num_fast_eq_op(data, x, y)); "
  "(void *data, object ptr, object x, object y)"
  " if (obj_is_int(x) && obj_is_int(y)) return make_boolean(obj_obj2int(x) == obj_obj2int(y));
    return Cyc_num_fast_eq_op(data, x, y); ")

;; ---------- vectors : make-vector of Cyclone 0.36.0 does not fill a vector of 125000 elements or more (the loop goes to its length ,
;; that is 0 until the end of the loop) ; vector-copy uses make-vector

(define-c r7:big-vector ; (r7:big-vector length fill) , the code of make-vector of Cyclone , with the loop corrected
  "(void *data, int argc, closure _, object k, object len, object fill)"
  " int i, n, heap_grown;
    vector v;
    make_pair(tmp_pair, NULL, NULL);
    make_c_opaque(opq, NULL);
    n = obj_obj2int(len);
    v = gc_alloc(((gc_thread_data *) data)->heap, sizeof(vector_type) + sizeof(object) * n, boolean_f, (gc_thread_data *) data, &heap_grown);
    v->hdr.mark = ((gc_thread_data *) data)->gc_alloc_color;
    v->hdr.grayed = 0;
    v->hdr.immutable = 0;
    v->tag = double_tag;
    v->num_elements = 0;
    v->elements = (object *) (((char *) v) + sizeof(vector_type));
    car(&tmp_pair) = fill;
    add_mutation(data, &tmp_pair, -2, fill);
    opaque_ptr(&opq) = v;
    add_mutation(data, &opq, -2, v);
    for (i = 0; i < n; i++) v->elements[i] = fill;
    v->tag = vector_tag;
    v->num_elements = n;
    return_closcall1(data, k, v); ")
(define (r7:make-vector n . fill)
  (let ((fill (if (null? fill) #f (car fill))))
    (if (and (exact-integer? n) (>= n 100000)) (r7:big-vector n fill) (make-vector n fill))))
(define (r7:vector-copy v . range)
  (let* ((start (if (null? range) 0 (car range))) (end (if (or (null? range) (null? (cdr range))) (vector-length v) (cadr range))) (new (r7:make-vector (- end start) #f)))
    (let turn ((i start)) (if (< i end) (begin (vector-set! new (- i start) (vector-ref v i)) (turn (+ i 1))) new))))

;; ---------- strings : string-ref of Cyclone counts the characters from the beginning when the string has one that is not ASCII :
;; the procedures that go through a string read it with read-char , their time is proportional to its length

(define (r7:string->reversed s) ; the list of the characters , the last one first
  (let ((n (string-length s)))
    (if (< n 32)
	(let turn ((i 0) (l '())) (if (= i n) l (turn (+ i 1) (cons (string-ref s i) l))))
	(let ((p (open-input-string s))) (let turn ((l '())) (let ((c (read-char p))) (if (eof-object? c) l (turn (cons c l)))))))))
(define (r7:string->vector s . range)
  (let* ((s (if (null? range) s (apply string-copy s range))) (v (r7:make-vector (string-length s) #f)))
    (let turn ((l (r7:string->reversed s)) (i (- (string-length s) 1))) (if (< i 0) v (begin (vector-set! v i (car l)) (turn (cdr l) (- i 1)))))))
(define (r7:string->list s . range) (reverse (r7:string->reversed (if (null? range) s (apply string-copy s range)))))
(define (r7:string-for-each f s . ls) (apply for-each f (r7:string->list s) (map r7:string->list ls)))
(define (r7:string-map f s . ls) (list->string (apply map f (r7:string->list s) (map r7:string->list ls))))


;; ---------- ports : a string or a file read is a record #(marker type characters index line column length)

(define r7:text-type (r7:make-rtd 'string-port '(characters index line column length)))
(define (r7:text? p) (and (r7:record? p) (eq? (vector-ref p 1) r7:text-type)))
(define (r7:open-input-string s) (let ((v (r7:string->vector s))) (vector r7:marker r7:text-type v 0 1 0 (vector-length v))))
(define r7:eof (eof-object))
(define (r7:text-read! p)
  (let ((i (vector-ref p 3)))
    (if (= i (vector-ref p 6))
	r7:eof
	(let ((c (vector-ref (vector-ref p 2) i)))
	  (vector-set! p 3 (+ i 1))
	  (if (char=? c #\newline)
	      (begin (vector-set! p 4 (+ (vector-ref p 4) 1)) (vector-set! p 5 0))
	      (vector-set! p 5 (+ (vector-ref p 5) 1)))
	  c))))
(define (r7:text-peek p) (let ((i (vector-ref p 3))) (if (= i (vector-ref p 6)) r7:eof (vector-ref (vector-ref p 2) i))))
(define (r7:unread! p n) ; the n last characters are given back
  (let* ((i (- (vector-ref p 3) n)) (v (vector-ref p 2)))
    (let turn ((k i)) (if (< k (vector-ref p 3)) (begin (if (char=? (vector-ref v k) #\newline) (vector-set! p 4 (- (vector-ref p 4) 1))) (turn (+ k 1)))))
    (vector-set! p 3 i)
    (vector-set! p 5 (let turn ((k i) (column 0)) (if (or (= k 0) (char=? (vector-ref v (- k 1)) #\newline)) column (turn (- k 1) (+ column 1)))))))
(define (r7:port-location p) (if (r7:text? p) (vector (vector-ref p 4) (vector-ref p 5) (+ (vector-ref p 3) 1)) (vector #f #f #f)))
(define (r7:input-of port) (if (pair? port) (car port) (r7:current-input-port)))
(define (r7:output-of port) (if (pair? port) (car port) (r7:current-output-port)))
(define (r7:read-char . port) (let ((p (r7:input-of port))) (if (r7:text? p) (r7:text-read! p) (read-char p))))
(define (r7:peek-char . port) (let ((p (r7:input-of port))) (if (r7:text? p) (r7:text-peek p) (peek-char p))))
(define (r7:char-ready? . port) (let ((p (r7:input-of port))) (if (r7:text? p) #t (char-ready? p))))
(define (r7:read-line . port)
  (let ((p (r7:input-of port)))
    (let turn ((l '()))
      (let ((c (r7:read-char p)))
	(cond ((eof-object? c) (if (null? l) c (list->string (reverse l)))) ((char=? c #\newline) (list->string (reverse l))) (else (turn (cons c l))))))))
(define (r7:read-string k . port)
  (let ((p (r7:input-of port)))
    (let turn ((l '()) (k k))
      (if (= k 0)
	  (list->string (reverse l))
	  (let ((c (r7:read-char p))) (if (eof-object? c) (if (null? l) c (list->string (reverse l))) (turn (cons c l) (- k 1))))))))
(define (r7:input-port? p) (or (r7:text? p) (and (port? p) (input-port? p))))
(define (r7:output-port? p) (and (port? p) (output-port? p)))
(define (r7:port? p) (or (r7:text? p) (port? p)))
(define (r7:textual-port? p) (or (r7:text? p) (and (port? p) (textual-port? p))))
(define (r7:binary-port? p) (and (port? p) (binary-port? p)))
(define (r7:input-port-open? p) (or (r7:text? p) (input-port-open? p)))
(define (r7:close-port p) (if (not (r7:text? p)) (close-port p)))
(define (r7:close-input-port p) (r7:close-port p))
(define (r7:close-output-port p) (close-port p))
(define (r7:call-with-port port f)
  (call-with-values (lambda () (f port)) (lambda results (r7:close-port port) (apply values results))))
(define (r7:call-with-input-file file f) (r7:call-with-port (r7:open-input-file file) f))
(define (r7:call-with-output-file file f) (r7:call-with-port (r7:open-output-file file) f))
;; a file is read whole : peek-char then read-char of Cyclone 0.36.0 lose a character of several bytes at the end of the buffer
(define (r7:open-input-file file)
  (if (file-exists? file)
      (let* ((p (open-input-file file))
	     (v (let turn ((l '()) (n 0))
		  (let ((c (read-char p)))
		    (if (eof-object? c)
			(let ((v (r7:make-vector n #f))) (let fill ((l l) (i (- n 1))) (if (< i 0) v (begin (vector-set! v i (car l)) (fill (cdr l) (- i 1))))))
			(turn (cons c l) (+ n 1)))))))
	(close-port p)
	(vector r7:marker r7:text-type v 0 1 0 (vector-length v)))
      (r7:raise (r7:make-error-object 'file-error "open-input-file: no such file" (list file)))))
(define (r7:open-output-file file) (open-output-file file))
(define (r7:with-output-to-file file thunk)
  (let ((p (r7:open-output-file file)))
    (r7:call-with-parameters (list r7:current-output-port) (list p) (lambda () (r7:call-with-port p (lambda (p) (thunk)))))))
(define (r7:with-input-from-file file thunk)
  (let ((p (r7:open-input-file file)))
    (r7:call-with-parameters (list r7:current-input-port) (list p) (lambda () (r7:call-with-port p (lambda (p) (thunk)))))))
(define (r7:with-output-to-string thunk)
  (let ((p (open-output-string))) (r7:call-with-parameters (list r7:current-output-port) (list p) thunk) (get-output-string p)))
(define (r7:call-with-output-string f) (let ((p (open-output-string))) (f p) (get-output-string p)))
(define (r7:newline . port) (write-char #\newline (r7:output-of port)))
(define (r7:write-char c . port) (write-char c (r7:output-of port)))
(define (r7:write-string s . rest)
  (let ((p (r7:output-of rest)) (range (if (pair? rest) (cdr rest) '()))) (display (if (pair? range) (apply string-copy s range) s) p)))
(define (r7:flush-output-port . port) (flush-output-port (r7:output-of port)))
(define (r7:write-u8 x . port) (write-u8 x (r7:output-of port)))


;; ---------- the process , the environments

(define (r7:exit . code)
  (flush-output-port (current-output-port))
  (exit (cond ((null? code) 0) ((eq? (car code) #t) 0) ((eq? (car code) #f) 1) (else (car code)))))
(define r7:emergency-exit r7:exit)
(define (r7:jiffies-per-second) 1000000)
(define (r7:current-jiffy) (exact (round (* 1000000 (/ (current-jiffy) (jiffies-per-second))))))
(define (r7:features) '(r7rs full-unicode cyclone scheme+))
(define (r7:environment . libraries) #f)
(define (r7:interaction-environment) #f)


;; ---------- hash tables : #(marker type buckets count same? hash) ; a bucket is a list of (key . value). The garbage collector moves
;; the pairs , the vectors and the procedures : in a table of eq? or eqv? they are all in the bucket 0

(define r7:table-type (r7:make-rtd 'hash-table '(buckets count same? hash)))
(define (r7:hash-table? x) (r7:record-is? x r7:table-type))
(define (r7:address-hash x)
  (cond ((symbol? x) (r7:address x)) ((char? x) (char->integer x)) ((r7:exact-integer? x) (remainder (abs x) 67108859)) (else 0)))
(define (r7:string-hash s . bound)
  (let ((h (let turn ((l (r7:string->list s)) (h 7)) (if (null? l) h (turn (cdr l) (remainder (+ (* h 31) (char->integer (car l))) 67108859))))))
    (if (pair? bound) (remainder h (car bound)) h)))
(define (r7:hash x . bound)
  (let ((h (let walk ((x x) (depth 6))
	     (cond ((symbol? x) (r7:address x))
		   ((string? x) (r7:string-hash x))
		   ((pair? x) (if (= depth 0) 1 (remainder (+ (* 31 (walk (car x) (- depth 1))) (walk (cdr x) (- depth 1)) 3) 67108859)))
		   ((r7:flonum? x) (if (and (r7:finite-flonum? x) (< (abs x) (r7:real "1e15"))) (remainder (abs (exact (floor x))) 67108859) 5))
		   ((vector? x) (vector-length x))
		   (else (r7:address-hash x))))))
    (if (pair? bound) (remainder h (car bound)) h)))
(define r7:hash-by-identity r7:address-hash)
(define (r7:make-hash-table . options) ; a procedure or a symbol (eq? ...) , then the hash function and the size (not used)
  (let* ((o (if (pair? options) (car options) equal?)) (same? (cond ((eq? o 'eq?) eq?) ((eq? o 'eqv?) eqv?) ((r7:procedure? o) o) (else equal?))))
    (vector r7:marker r7:table-type (make-vector 16 '()) 0 same?
	    (cond ((or (eq? same? eq?) (eq? same? eqv?)) r7:address-hash) ((eq? same? string=?) r7:string-hash) ((eq? same? equal?) r7:hash) (else (lambda (x) 0))))))
(define (r7:table-entry h k) ; the pair (key . value) , or #f
  (let* ((buckets (vector-ref h 2)) (bucket (vector-ref buckets (remainder ((vector-ref h 5) k) (vector-length buckets)))) (same? (vector-ref h 4)))
    (cond ((eq? same? eq?) (assq k bucket))
	  (else (let turn ((l bucket)) (cond ((null? l) #f) ((same? k (caar l)) (car l)) (else (turn (cdr l)))))))))
(define (r7:hash-table-set! h k v)
  (let ((e (r7:table-entry h k)))
    (if e
	(set-cdr! e v)
	(begin
	  (if (> (vector-ref h 3) (* 2 (vector-length (vector-ref h 2)))) (r7:table-grow! h))
	  (let* ((buckets (vector-ref h 2)) (i (remainder ((vector-ref h 5) k) (vector-length buckets))))
	    (vector-set! buckets i (cons (cons k v) (vector-ref buckets i)))
	    (vector-set! h 3 (+ (vector-ref h 3) 1)))))))
(define (r7:table-grow! h)
  (let* ((old (vector-ref h 2)) (n (* 4 (vector-length old))) (new (r7:make-vector n '())) (hash (vector-ref h 5)))
    (vector-for-each (lambda (bucket) (for-each (lambda (e) (let ((i (remainder (hash (car e)) n))) (vector-set! new i (cons e (vector-ref new i))))) bucket)) old)
    (vector-set! h 2 new)))
(define (r7:table-ref h k) (let ((e (r7:table-entry h k))) (and e (cdr e)))) ; #f for an absent key
(define (r7:hash-table-ref h k . r)
  (let ((e (r7:table-entry h k)))
    (cond (e (if (and (pair? r) (pair? (cdr r))) ((cadr r) (cdr e)) (cdr e)))
	  ((pair? r) ((car r)))
	  (else (r7:error "hash-table-ref: no value for the key" k)))))
(define (r7:hash-table-ref/default h k default) (let ((e (r7:table-entry h k))) (if e (cdr e) default)))
(define (r7:hash-table-exists? h k) (if (r7:table-entry h k) #t #f))
(define r7:hash-table-contains? r7:hash-table-exists?)
(define (r7:hash-table-delete! h k)
  (let ((e (r7:table-entry h k)))
    (if e
	(let* ((buckets (vector-ref h 2)) (i (remainder ((vector-ref h 5) k) (vector-length buckets))))
	  (vector-set! buckets i (r7:remove (lambda (x) (eq? x e)) (vector-ref buckets i)))
	  (vector-set! h 3 (- (vector-ref h 3) 1))))))
(define (r7:table-entries h) (apply append (vector->list (vector-ref h 2))))
(define (r7:hash-table-size h) (vector-ref h 3))
(define (r7:hash-table->alist h) (map (lambda (e) (cons (car e) (cdr e))) (r7:table-entries h)))
(define (r7:hash-table-keys h) (map car (r7:table-entries h)))
(define (r7:hash-table-values h) (map cdr (r7:table-entries h)))
(define (r7:hash-table-walk h f) (for-each (lambda (e) (f (car e) (cdr e))) (r7:table-entries h)))
(define (r7:hash-table-fold h f acc) (r7:fold (lambda (e acc) (f (car e) (cdr e) acc)) acc (r7:table-entries h)))
(define (r7:hash-table-update! h k f . r) (r7:hash-table-set! h k (f (apply r7:hash-table-ref h k r))))
(define (r7:hash-table-update!/default h k f default) (r7:hash-table-set! h k (f (r7:hash-table-ref/default h k default))))
(define (r7:hash-table-copy h . ignored)
  (vector r7:marker r7:table-type (vector-map (lambda (b) (map (lambda (e) (cons (car e) (cdr e))) b)) (vector-ref h 2)) (vector-ref h 3) (vector-ref h 4) (vector-ref h 5)))
(define (r7:alist->hash-table l . args)
  (let ((h (apply r7:make-hash-table args))) (for-each (lambda (p) (if (not (r7:table-entry h (car p))) (r7:hash-table-set! h (car p) (cdr p)))) l) h))

;; ---------- SRFI 1

(define (r7:xcons a b) (cons b a))
(define (r7:any pred l . ls)
  (if (null? ls)
      (let turn ((l l)) (and (pair? l) (if (null? (cdr l)) (pred (car l)) (or (pred (car l)) (turn (cdr l))))))
      (let turn ((ls (cons l ls))) (and (r7:every1 pair? ls) (or (apply pred (map car ls)) (turn (map cdr ls)))))))
(define (r7:every1 pred l) (or (null? l) (and (pred (car l)) (r7:every1 pred (cdr l)))))
(define (r7:every pred l . ls)
  (if (null? ls)
      (let turn ((l l)) (or (not (pair? l)) (if (null? (cdr l)) (pred (car l)) (and (pred (car l)) (turn (cdr l))))))
      (let turn ((ls (cons l ls)) (last #t))
	(if (r7:every1 pair? ls) (let ((v (apply pred (map car ls)))) (and v (turn (map cdr ls) v))) last))))
(define (r7:fold f acc l . ls)
  (if (null? ls)
      (let turn ((l l) (acc acc)) (if (pair? l) (turn (cdr l) (f (car l) acc)) acc))
      (let turn ((ls (cons l ls)) (acc acc))
	(if (r7:every1 pair? ls) (turn (map cdr ls) (apply f (append (map car ls) (list acc)))) acc))))
(define (r7:fold-right f acc l . ls)
  (if (null? ls)
      (let turn ((l (reverse l)) (acc acc)) (if (pair? l) (turn (cdr l) (f (car l) acc)) acc))
      (let turn ((ls (cons l ls)))
	(if (r7:every1 pair? ls) (apply f (append (map car ls) (list (turn (map cdr ls))))) acc))))
(define (r7:reduce f default l) (if (null? l) default (r7:fold f (car l) (cdr l))))
(define (r7:reduce-right f default l)
  (if (null? l) default (let turn ((l l)) (if (pair? (cdr l)) (f (car l) (turn (cdr l))) (car l)))))
(define (r7:unfold stop? mapper successor seed . tail)
  (let turn ((seed seed) (acc '()))
    (if (stop? seed) (append (reverse acc) (if (pair? tail) ((car tail) seed) '())) (turn (successor seed) (cons (mapper seed) acc)))))
(define (r7:unfold-right stop? mapper successor seed . tail)
  (let turn ((seed seed) (acc (if (pair? tail) (car tail) '()))) (if (stop? seed) acc (turn (successor seed) (cons (mapper seed) acc)))))
(define (r7:filter pred l) (let turn ((l l) (acc '())) (if (pair? l) (turn (cdr l) (if (pred (car l)) (cons (car l) acc) acc)) (reverse acc))))
(define (r7:remove pred l) (r7:filter (lambda (x) (not (pred x))) l))
(define (r7:partition pred l) (values (r7:filter pred l) (r7:remove pred l)))
(define (r7:filter-map f l . ls) (r7:filter (lambda (x) x) (apply map (lambda args (apply f args)) l ls)))
(define (r7:append-map f l . ls) (apply append (apply map (lambda args (apply f args)) l ls)))
(define (r7:find-tail pred l) (let turn ((l l)) (and (pair? l) (if (pred (car l)) l (turn (cdr l))))))
(define (r7:find pred l) (let ((t (r7:find-tail pred l))) (and t (car t))))
(define (r7:list-index pred l . ls)
  (let turn ((ls (cons l ls)) (i 0)) (and (r7:every1 pair? ls) (if (apply pred (map car ls)) i (turn (map cdr ls) (+ i 1))))))
(define (r7:count pred l . ls)
  (let turn ((ls (cons l ls)) (n 0)) (if (r7:every1 pair? ls) (turn (map cdr ls) (if (apply pred (map car ls)) (+ n 1) n)) n)))
(define (r7:iota n . r)
  (let ((start (if (pair? r) (car r) 0)) (step (if (and (pair? r) (pair? (cdr r))) (cadr r) 1)))
    (do ((i (- n 1) (- i 1)) (l '() (cons (+ start (* i step)) l))) ((< i 0) l))))
(define (r7:last-pair l) (if (pair? (cdr l)) (r7:last-pair (cdr l)) l))
(define (r7:last l) (car (r7:last-pair l)))
(define (r7:take l k) (let turn ((l l) (k k) (acc '())) (if (= k 0) (reverse acc) (turn (cdr l) (- k 1) (cons (car l) acc)))))
(define (r7:drop l k) (if (= k 0) l (r7:drop (cdr l) (- k 1))))
(define (r7:proper-length l) (let turn ((l l) (n 0)) (if (pair? l) (turn (cdr l) (+ n 1)) n)))
(define (r7:take-right l k) (r7:drop l (- (r7:proper-length l) k)))
(define (r7:drop-right l k) (r7:take l (- (r7:proper-length l) k)))
(define (r7:split-at l k) (values (r7:take l k) (r7:drop l k)))
(define (r7:take-while pred l) (let turn ((l l) (acc '())) (if (and (pair? l) (pred (car l))) (turn (cdr l) (cons (car l) acc)) (reverse acc))))
(define (r7:drop-while pred l) (let turn ((l l)) (if (and (pair? l) (pred (car l))) (turn (cdr l)) l)))
(define (r7:span pred l) (values (r7:take-while pred l) (r7:drop-while pred l)))
(define (r7:break pred l) (r7:span (lambda (x) (not (pred x))) l))
(define (r7:delete x l . same) (let ((same? (if (pair? same) (car same) equal?))) (r7:remove (lambda (y) (same? x y)) l)))
(define (r7:delete-duplicates l . same)
  (let ((same? (if (pair? same) (car same) equal?)))
    (let turn ((l l) (acc '()))
      (if (pair? l) (turn (cdr l) (if (r7:any (lambda (y) (same? y (car l))) acc) acc (cons (car l) acc))) (reverse acc)))))
(define (r7:concatenate ls) (apply append ls))
(define (r7:cons* x . l) (if (null? l) x (cons x (apply r7:cons* l))))
(define (r7:append-reverse a b) (if (pair? a) (r7:append-reverse (cdr a) (cons (car a) b)) b))
(define (r7:alist-cons a b l) (cons (cons a b) l))
(define (r7:alist-copy l) (map (lambda (p) (if (pair? p) (cons (car p) (cdr p)) p)) l))
(define (r7:alist-delete x l . same) (let ((same? (if (pair? same) (car same) equal?))) (r7:remove (lambda (p) (same? x (car p))) l)))
(define (r7:list-tabulate n f) (map f (r7:iota n)))
(define (r7:make-initialized-list n f) (r7:list-tabulate n f))
(define (r7:proper-list? x) (or (null? x) (and (pair? x) (list? x))))
(define (r7:dotted-list? x) (cond ((pair? x) (r7:dotted-list? (cdr x))) (else (not (null? x)))))
(define (r7:null-list? x) (null? x))
(define (r7:not-pair? x) (not (pair? x)))
(define (r7:fourth l) (list-ref l 3))
(define (r7:fifth l) (list-ref l 4))
(define (r7:unzip1 l) (map car l))
(define (r7:zip l . ls) (apply map list l ls))
(define (r7:lset-adjoin same? l . xs) (r7:fold (lambda (x l) (if (r7:any (lambda (y) (same? y x)) l) l (cons x l))) l xs))
(define (r7:lset-union same? . ls)
  (r7:reduce (lambda (l acc) (r7:fold (lambda (x acc) (if (r7:any (lambda (y) (same? y x)) acc) acc (cons x acc))) acc l)) '() ls))
(define (r7:lset-intersection same? l . ls) (r7:filter (lambda (x) (r7:every1 (lambda (m) (r7:any (lambda (y) (same? x y)) m)) ls)) l))
(define (r7:lset-difference same? l . ls)
  (r7:filter (lambda (x) (r7:every1 (lambda (m) (not (r7:any (lambda (y) (same? x y)) m))) ls)) l))

;; ---------- SRFI 13 , a part

(define (r7:string-null? s) (= (string-length s) 0))
(define (r7:string-prefix? p s) (and (<= (string-length p) (string-length s)) (string=? p (substring s 0 (string-length p)))))
(define (r7:string-suffix? p s) (let ((n (string-length s)) (m (string-length p))) (and (<= m n) (string=? p (substring s (- n m) n)))))
(define (r7:string-join l . r)
  (let ((sep (if (pair? r) (car r) " ")))
    (if (null? l) "" (apply string-append (car l) (r7:append-map (lambda (s) (list sep s)) (cdr l))))))
(define (r7:string-contains s p)
  (let ((n (string-length s)) (m (string-length p)))
    (let turn ((i 0)) (cond ((> (+ i m) n) #f) ((string=? p (substring s i (+ i m))) i) (else (turn (+ i 1)))))))
(define (r7:string-take s n) (substring s 0 n))
(define (r7:string-drop s n) (substring s n (string-length s)))
(define (r7:string-take-right s n) (substring s (- (string-length s) n) (string-length s)))
(define (r7:string-drop-right s n) (substring s 0 (- (string-length s) n)))


;; ---------- used by the code that the expander writes

(define (r7:case-lambda . clauses) ; (minimum . exact?) procedure ...
  (lambda args
    (let ((n (length args)))
      (let turn ((cs clauses))
	(cond ((null? cs) (r7:error "case-lambda: no clause for these arguments:" args))
	      ((if (cdaar cs) (= n (caaar cs)) (>= n (caaar cs))) (apply (cdar cs) args))
	      (else (turn (cdr cs))))))))

(define (r7:unspecified) (if #f #f))


;; ---------- the identifiers renamed by the macros (expander.scm) : syntax->datum of Scheme+ takes away the renaming

(define r7:identifiers (r7:make-hash-table 'eq?)) ; alias -> (symbol . environment)
(define (r7:base-name id) (let ((a (r7:table-ref r7:identifiers id))) (if a (r7:base-name (car a)) id)))

(define (r7:strip x) ; a datum without alias ; the same object when there is none
  (cond ((symbol? x) (r7:base-name x))
	((pair? x) (let ((a (r7:strip (car x))) (d (r7:strip (cdr x)))) (if (and (eq? a (car x)) (eq? d (cdr x))) x (cons a d))))
	((vector? x) (let ((l (map r7:strip (vector->list x)))) (if (r7:every eq? l (vector->list x)) x (list->vector l))))
	(else x)))

(define r7:gensym ; a new symbol
  (let ((n 0))
    (lambda name (set! n (+ n 1)) (string->symbol (string-append "{" (if (pair? name) (if (symbol? (car name)) (symbol->string (car name)) (car name)) "g") "}-" (number->string n))))))
