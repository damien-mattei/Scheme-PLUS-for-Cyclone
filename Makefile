# Makefile of Scheme+ for Cyclone (Cyclone 0.36.0)
# author: Damien Mattei

# make           : builds the expander of Scheme+ (expander/) , expands every library of Scheme+ with it (tools/make-libraries) and
#                  compiles the result with Cyclone : lib/scheme-plus/*.o , and the two parsers lib/*-infix2prefix4cyclone. The macros of
#                  Cyclone are not hygienic : the converted programs and the libraries are plain code , without macro.
#                  make CYCLONE=/path/bin/cyclone the first time when cyclone is not in the PATH (the path is kept in .cyclone)
#                  About one minute on 8 cores ; make JOBS=2 for 2 compilations at the same time (default : 8)
# make test      : the tests (tests/annotation.sh , tests/errors.sh , tests/run-tests.sh , and tests/sweet-testsuite.sh : the
#                  test suite of the sweet-expressions)
# make examples  : converts and compiles the examples (examples/Makefile)
# The generated files are in lib/ , tools/ , in the directories output_files_directory/ and in .cyclone

SHELL := /bin/bash

CYCLONE := $(or $(CYCLONE),$(shell cat .cyclone 2>/dev/null),cyclone)
JOBS := 8

# -O1 for the C compiler : the libraries are compiled twice faster than with -O2 , the converted programs are compiled with -O2.
# -no-batch : a library is compiled alone ; -CS true : no shared object (for the interpreter icyc) is linked
COMPILE = "$(CYCLONE)" -A lib -no-batch -CS true -COPT -O1

L := lib/scheme-plus
BASE := expander/r7rs.scm expander/writer.scm expander/reader.scm
EXPANDER := expander/evaluator.scm expander/expander.scm expander/standard.scm expander/dump.scm
SOURCES := $(wildcard Scheme+.sld Scheme+/*.sld SRFI-105/*.sld SRFI-110/*.sld *-infix2prefix4cyclone.scm)
PARSERS := lib/curly-infix2prefix4cyclone lib/sweet-infix2prefix4cyclone

# the libraries of Scheme+ are written in some parts , whose number is known after their expansion : a second make compiles them
all: .cyclone lib/tables.scm
	@$(MAKE) --no-print-directory -j$(JOBS) parsers

.cyclone:
	@command -v "$(CYCLONE)" > /dev/null || { echo "cyclone is not found : make CYCLONE=/path/of/cyclone"; exit 1; }
	@echo "$$(command -v "$(CYCLONE)")" > .cyclone

$(L)/base.sld: tools/library.sh $(BASE)
	@mkdir -p $(L)
	tools/library.sh base "" $(BASE) > $@

$(L)/expander.sld: tools/library.sh $(BASE) $(EXPANDER) expander/cyclone-names.scm
	@mkdir -p $(L)
	tools/library.sh --names $(BASE) $(EXPANDER) > lib/names.scm
	tools/library.sh expander " (scheme-plus base)" $(EXPANDER) expander/cyclone-names.scm lib/names.scm > $@

# cyclone gives the exit code 0 when the C compiler fails : the date of the file is checked
$(L)/%.o: $(L)/%.sld
	@echo "$(CYCLONE) $<"
	@$(COMPILE) $< > $(L)/$*.log 2>&1 ; test $@ -nt $< || { cat $(L)/$*.log; exit 1; }

$(L)/expander.o: $(L)/base.o

tools/make-libraries: tools/make-libraries.scm $(L)/expander.o
	@echo "$(CYCLONE) $<"
	@$(COMPILE) $< > $(L)/make-libraries.log 2>&1 ; test $@ -nt $(L)/expander.o || { cat $(L)/make-libraries.log; exit 1; }

# lib/tables.scm is written the last one
lib/tables.scm: tools/make-libraries $(SOURCES)
	./tools/make-libraries
	@test $@ -nt tools/make-libraries

PARTS := $(patsubst %.sld,%.o,$(wildcard $(L)/runtime-*.sld $(L)/parser-*.sld $(L)/names.sld))

parsers: $(PARSERS)

$(PARSERS): lib/%: $(PARTS) lib/%.scm
	./cyclone+ $@.scm -COPT -O1

test: all
	tests/annotation.sh
	tests/errors.sh
	tests/run-tests.sh
	tests/sweet-testsuite.sh

examples: all
	$(MAKE) -C examples

.PHONY: all parsers test examples
