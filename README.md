<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for Cyclone<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Cyclone is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser , then compiled by Cyclone , and they import themselves the libraries of R7RS that they use).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-TR7" target="_blank">TR7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The first version of Scheme+ for Cyclone , at the level of the version 23.0 of the other versions (Racket , Guile , Kawa ,
CHICKEN , Chez Scheme , Gambit , MIT Scheme , Loko Scheme , Gauche , Larceny , s7 , Gerbil) : the libraries of Scheme+ and the
parser are translated from the s7 version , with the same features : infix with operator precedence (Pratt parser) , chained
comparisons that evaluate a middle operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and
slices , def with return , overloading , the pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF , the declaration
<code>(declare-literal op ...)</code> , the type annotation (ANNOTATION-ON) and the loops for , while and do ... while
translated with it into loops with arguments (the pragmas LOOPS-OFF / LOOPS-ON). The programs can also be written with the
sweet-expressions (SRFI 110).</p>
<p><b>Cyclone compiles Scheme to C</b> , and the converted programs are compiled into executable programs. Its macros are not
hygienic : the parser of Scheme+ for Cyclone contains then an expander of R7RS , with hygienic macros (expander/) , and <b>the
converted program is plain code</b> , where all the macros of Scheme+ and of the program are expanded and the libraries of the
user written with the program. A program is written in R7RS , as for the other versions of Scheme+.</p>

<h3>Requirements and build</h3>
<p><b>Cyclone 0.36.0</b> (<a href="https://justinethier.github.io/cyclone/" target="_blank">Cyclone Scheme</a> , developed and
tested on x86-64 under <b>Linux</b>) , with the C compiler that it uses , and nothing else. In the directory of Scheme+ for
Cyclone :</p>
<pre>
make CYCLONE=/path/to/cyclone
</pre>
<p>expands the 75 libraries of Scheme+ and compiles them in lib/ , in about one minute (8 compilations at the same time ;
<code>make JOBS=2</code> for 2). When cyclone is in the PATH , <code>make</code> alone is enough ; the path is kept in the file
.cyclone , used by the parsers , the tests and the examples.</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4cyclone</b> (&lt;dir&gt; is the directory of Scheme+ for
Cyclone) , then compiled :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4cyclone program+.scm &gt; program.scm
&lt;dir&gt;/cyclone+ program.scm
./program arguments ...
</pre>
<p><b>cyclone+</b> is a script that runs cyclone with the compiled libraries of Scheme+ (<code>cyclone -A &lt;dir&gt;/lib -no-batch
program.scm</code>) and other options if they are given (<code>-COPT -O1</code> for a faster compilation) ; it writes only the
errors , and its exit code is 1 when the C compiler fails (0 with cyclone). A small program is converted and compiled in one
or two seconds. The executable program , of about 5 MB , does not need the directory of Scheme+ nor Cyclone to run.</p>
<p><b>A defect of Cyclone 0.36.0</b> : its optimizer can move the reading of an element of a vector after a <code>vector-set!</code> on the
same vector , and the program then gives a wrong result , without any error. It happens in plain Scheme , and in Scheme+ with the type
annotation (<code>ANNOTATION-ON</code>). The option <b>-O0</b> of Cyclone (no optimization) avoids it , the program is then slower :</p>
<pre>
&lt;dir&gt;/cyclone+ program.scm -O0
</pre>
<p>An example is in the <a href="examples/benchmarks/r7rs/README.md">README of the R7RS benchmarks</a> , that are compiled with this option.</p>
<p>The options of the parser : <b>--verbose</b> , <b>--help</b> , <b>-I directory</b> (the libraries of the program) ,
<b>--prefix</b> (the program in prefix Scheme with the macros not expanded , to read it). The comments are not copied into the
converted file. The parser gives , before the expansion of the macros , the same code as the parser of Racket
(curly-infix2prefix4racket.rkt) , checked on the 46 programs of Scheme+ in curly infix of its tests (the only differences : an exact
rational number or an exact complex number , that Cyclone does not have , is written as an inexact one) , and on their 21 programs with the type
annotation.</p>
<p>Example :</p>
<pre>
(import (scheme base) (scheme write) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>
<p><b>A program imports itself the libraries of R7RS that it uses</b> : <code>(scheme base)</code> , <code>(scheme
write)</code> for display , <code>(scheme inexact)</code> for sqrt , exp , sin ... , <code>(scheme cxr)</code> for caddr ,
<code>(scheme char)</code> , <code>(scheme read)</code> , <code>(scheme case-lambda)</code> ... All the imports are at the
beginning of the program. The other procedures of Cyclone are in the library <code>(cyclone base)</code> , always with only :
<code>(import (only (cyclone base) Cyc-version))</code>.</p>
<p><b>A library of the program</b> (define-library) is converted as a program , in a file lib/NAME.sld for example (a library
(my lib) in lib/my/lib.sld) ; the parser finds it with <b>-I lib</b> and writes it in the converted program , that is then a
single file. The <a href="examples/Makefile">Makefile of the examples</a> does it for the library of matrices of the neural
network.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a fixnum ,
v[i] of a vector ... In the converted program <b>they are small operations written in C</b>
(define-c of Cyclone , at the beginning of the program) , that the compiler puts in the place of the call : an operation of two
flonums , or of two integers , is computed there. <b>They check the types</b> : with other numbers , an exact 3 given for a
flonum , they give the result of the generic operation of Cyclone. For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x) (%r7:fl+ 1.0 (%r7:fl* x (%r7:fl+ 2.0 (%r7:fl* x 3.0)))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>.</p>
<p>The times of the benchmarks of Scheme+ (<a href="examples/benchmarks">examples/benchmarks</a> , translated from Scheme+
for Racket , <b>examples/benchmarks/run-benchmarks.sh</b>) , in ms (the median of 3 elapsed times , on the performance
cores , each run alone) , without the annotation and with it (prefix source / infix source) :</p>
<table>
<tr><th></th><th>flonums</th><th>product of matrices</th><th>integers (Syracuse)</th><th>trapezoids</th></tr>
<tr><td>Scheme (without Scheme+)</td><td>1530</td><td>3070</td><td>2310</td><td>620</td></tr>
<tr><td>Scheme+ without the annotation</td><td>1600 / 1860</td><td>3000 / 13950</td><td>2310 / 4660</td><td>620 / 1140</td></tr>
<tr><td>Scheme+ with the annotation</td><td>1080 / 850</td><td>2260 / 2370</td><td>2150 / 2230</td><td>460 / 410</td></tr>
</table>
<p>All the versions give the same results. With the annotation a program of Scheme+ in infix runs faster than the same program
written in Scheme : the operations of two flonums or of two integers do not call the generic operations of Cyclone , and a loop
translated gives its result as a value , without assignment. Without it , the square brackets (that find the type of the container
at each access) and the variables assigned by the loop for make the product of matrices in infix 5 times slower.</p>

<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for Cyclone : SRFI-110/kernel.sld) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4cyclone , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4cyclone program-sweet+.scm &gt; program.scm
</pre>
<p>Example :</p>
<pre>
import (scheme base) (scheme write) (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code> , after the import.
An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the reader of R7RS. The
parser gives the same code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated ones , with
the annotation). The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4cyclone.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program , and for a name used and not defined.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of R7RS and of (Scheme+).</li>
<li>The overloaded operator gets its original from the value of its name imported by the program , or from a library given
by its name : <code>(overload-operator * (scheme base) multiply-matrix-matrix (matrix? matrix?))</code>. A library that
overloads an operator excludes it from its imports and exports it , and the programs that use it exclude it from their
other imports (see <a href="examples/matrix-by-vectors%2B.scm">examples/matrix-by-vectors+.scm</a> and the neural
network). A procedure defined before the overload keeps the original operator.</li>
<li><b>There are no keyword arguments</b> : the optional parameters are those of R7RS , a rest parameter (<code>(define (f
a . r) ...)</code>) or case-lambda.</li>
<li>The records are those of R7RS (define-record-type) ; the arrays of SRFI 25 (make-array , shape , array-ref ...) , that
the square brackets read , are given by (Scheme+). The format of Racket and Guile (~a ~s ~% ...) is in
<code>(import (only (Scheme+ cyclone-names) format))</code>.</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3 id="rules">Rules of Cyclone</h3>
<ul>
<li><b>There are no exact rational numbers</b> : 1/2 and <code>(/ 1 2)</code> are 0.5. <code>(exact 0.5)</code> is an error in a
program of Scheme+ (Cyclone gives 1).</li>
<li>There are no exact complex numbers : <code>(sqrt -4)</code> is 0.0+2.0i. <code>(sin 0)</code> is 0.0.</li>
<li>The assignment of a variable that is defined nowhere is not an error (the parser gives a warning).</li>
<li><b>Scheme+ replaces some procedures of Cyclone 0.36.0</b> (expander/r7rs.scm) , in the converted programs only :
<ul>
<li>a flonum written in a program keeps all its digits (Cyclone keeps 15) , and the flonums are written with the digits needed to
read the same number again ;</li>
<li>quotient , remainder , modulo and / of integers of more than 30 bits (the small integers of Cyclone) give the right result , a
small integer when it is small ; + , - and * of big integers can still give a small result that vector-ref does not accept as an
index : <code>(quotient n 1)</code> makes it a small integer ;</li>
<li><code>(- 0.0)</code> is -0.0 ;</li>
<li>make-vector fills a vector of more than 125000 elements ;</li>
<li>procedure? , equal? , the records , the errors , guard , dynamic-wind , the parameters , the hash tables , read and the
input ports of characters.</li>
</ul></li>
<li><b>A macro of the program</b> is written with syntax-rules , or with syntax-case (the one of Scheme+) :
<pre>
(import (scheme base) (scheme write) (Scheme+) (Scheme+ syntax-case))

(define-syntax add2
  (syntax-case-transformer
    (lambda (stx) (syntax-case stx () ((_ a b) #'(+ a b))))))
</pre>
or with er-macro-transformer (<code>(import (only (cyclone base) er-macro-transformer))</code>). A macro is expanded by the
parser , before the program runs.</li>
<li>When an error stops a program , the message is written on stderr , and the exit code is 1.</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> runs the tests of Scheme+ for s7 translated for Cyclone (<b>tests/run-tests.sh</b>) and those of the
operations replaced (tests/test-cyclone+.scm) : 823 checks , all pass but 3 that are known differences of Cyclone , listed with
their reason in <a href="tests/cyclone-differences.scm">tests/cyclone-differences.scm</a> ; the checks of the annotation with a library
(tests/annotation.sh) and of the place of the errors of reading (tests/errors.sh) ; then the test suite of the sweet-expression
reader of the <a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a> (tests/sweet-testsuite.sh ,
456 tests : all pass in the strict SRFI 105 mode ; in the mode of Scheme+ 449 pass , the 7 others are the curly brackets read as
infix with precedence , as in the other versions). The checks of rackunit are counted by the library (tests rackunit) of
tests/rackunit.sld , each failed check is displayed with its expected and actual values.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a>) , or by
<b>make examples</b> in the directory of Scheme+ for Cyclone : the converted files and the programs are in
output_files_directory/.</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b>.</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b>.</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4cyclone%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4cyclone+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket , with the library
<a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and · overloaded for the matrices , the square
brackets of the matrices overloaded in the library and used by the program) and the type annotation : the network is a
record built by a procedure with named arguments (<code>(make-ReseauRetroPropagation 'nc #(1 2 1) 'nbiter 5000
...)</code>) , its methods are procedures , with a fixed seed : the results are the same at each run.
<b>make retro</b> (about one minute : the network SINE learns in 58 s).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>
