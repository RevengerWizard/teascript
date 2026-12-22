##############################################################################
# Teascript top level Makefile for installation. Requires GNU Make.
#
# Suitable for POSIX platforms (Linux, *BSD, OSX etc.).
# Note: src/Makefile has many more configurable options.
#
# For MSVC, please follow the instructions given in src/msvcbuild.bat
# For MinGW and Cygwin, just run make.
#
# Based upon Makefile of LuaJIT by Mike Pall
##############################################################################

MAJVER = 0
MINVER = 0
ABIVER = 0.0

MMVERSION = $(MAJVER).$(MINVER)
VERSION = $(MMVERSION)

##############################################################################
#
# Change the installation path as needed.
# Note: PREFIX must be an absolute path!
#
export PREFIX = /usr/local
export MULTILIB = lib
##############################################################################

DPREFIX = $(DESTDIR)$(PREFIX)
INSTALL_BIN = $(DPREFIX)/bin
INSTALL_LIB = $(DPREFIX)/$(MULTILIB)
INSTALL_SHARE = $(DPREFIX)/share
INSTALL_DEFINC = $(DPREFIX)/include/tea-$(MMVERSION)
INSTALL_INC = $(INSTALL_DEFINC)

INSTALL_LMODD = $(INSTALL_SHARE)/tea
INSTALL_LMOD = $(INSTALL_LMODD)/$(ABIVER)
INSTALL_CMODD = $(INSTALL_LIB)/tea
INSTALL_CMOD = $(INSTALL_CMODD)/$(ABIVER)

INSTALL_TNAME = tea-$(VERSION)
INSTALL_TSYMNAME = tea
INSTALL_ANAME = libtea-$(ABIVER).a
INSTALL_SOSHORT1 = libtea-$(ABIVER).so
INSTALL_SOSHORT2 = libtea-$(ABIVER).so.$(MAJVER)
INSTALL_SONAME = libtea-$(ABIVER).so.$(VERSION)
INSTALL_DYLIBSHORT1 = libtea-$(ABIVER).dylib
INSTALL_DYLIBSHORT2 = libtea-$(ABIVER).$(MAJVER).dylib
INSTALL_DYLIBNAME = libtea-$(ABIVER).$(VERSION).dylib

INSTALL_STATIC = $(INSTALL_LIB)/$(INSTALL_ANAME)
INSTALL_DYN = $(INSTALL_LIB)/$(INSTALL_SONAME)
INSTALL_SHORT1 = $(INSTALL_LIB)/$(INSTALL_SOSHORT1)
INSTALL_SHORT2 = $(INSTALL_LIB)/$(INSTALL_SOSHORT2)
INSTALL_T = $(INSTALL_BIN)/$(INSTALL_TNAME)
INSTALL_TSYM = $(INSTALL_BIN)/$(INSTALL_TSYMNAME)

# Where tea_import looks for bundled modules (/usr/lib/teascript with PREFIX=/usr)
INSTALL_TEADIR = $(DPREFIX)/lib/teascript
INSTALL_TLIB = $(INSTALL_TEADIR)/lib
INSTALL_TSCRIPT = $(INSTALL_TEADIR)/script
INSTALL_TPACKAGE = $(INSTALL_TEADIR)/package

INSTALL_DIRS = $(INSTALL_TLIB) $(INSTALL_TSCRIPT) $(INSTALL_TPACKAGE) $(INSTALL_BIN) $(INSTALL_LIB) $(INSTALL_INC) \
	$(INSTALL_LMOD) $(INSTALL_CMOD)
UNINSTALL_DIRS = $(INSTALL_INC) \
	$(INSTALL_LMOD) $(INSTALL_LMODD) $(INSTALL_CMOD) $(INSTALL_CMODD)

RM = rm -f
MKDIR = mkdir -p
RMDIR = rmdir 2>/dev/null
SYMLINK = ln -sf
INSTALL_X = install -m 0755
INSTALL_F = install -m 0644
UNINSTALL = $(RM)
LDCONFIG = ldconfig -n 2>/dev/null
FILE_T = tea
FILE_A = libtea.a
FILE_SO = libtea.so
FILES_INC = tea.h tealib.h teaconf.h tea.hpp

ifeq (,$(findstring Windows,$(OS)))
	HOST_SYS := $(shell uname -s)
else
	HOST_SYS = Windows
endif
TARGET_SYS ?= $(HOST_SYS)

ifeq (Darwin,$(TARGET_SYS))
	INSTALL_SONAME = $(INSTALL_DYLIBNAME)
	INSTALL_SOSHORT1 = $(INSTALL_DYLIBSHORT1)
	INSTALL_SOSHORT2 = $(INSTALL_DYLIBSHORT2)
	LDCONFIG = :
endif

##############################################################################

TEST = python

INSTALL_DEP = src/tea

default all $(INSTALL_DEP):
	@echo "==== Building Teascript ===="
	$(MAKE) -C src
	@echo "==== Successfully built Teascript ===="

install: $(INSTALL_DEP)
	@echo "==== Installing Teascript to $(PREFIX) ===="
	$(MKDIR) $(INSTALL_DIRS)
	cd src && $(INSTALL_X) $(FILE_T) $(INSTALL_T)
	cd src && test -f $(FILE_A) && $(INSTALL_F) $(FILE_A) $(INSTALL_STATIC) || :
	$(RM) $(INSTALL_DYN) $(INSTALL_SHORT1) $(INSTALL_SHORT2)
	cd src && test -f $(FILE_SO) && \
		$(INSTALL_X) $(FILE_SO) $(INSTALL_DYN) && \
		( $(LDCONFIG) $(INSTALL_LIB) || : ) && \
		$(SYMLINK) $(INSTALL_SONAME) $(INSTALL_SHORT1) && \
		$(SYMLINK) $(INSTALL_SONAME) $(INSTALL_SHORT2) || :
	cd src && $(INSTALL_F) $(FILES_INC) $(INSTALL_INC)
	if [ -d src/lib ]; then cp -R src/lib/. $(INSTALL_TLIB)/; fi
	if [ -d src/script ]; then cp -R src/script/. $(INSTALL_TSCRIPT)/; fi
	$(SYMLINK) $(INSTALL_TNAME) $(INSTALL_TSYM)
	@echo "==== Successfully installed Teascript to $(PREFIX) ===="

uninstall:
	@echo "==== Uninstalling Teascript from $(PREFIX) ===="
	$(UNINSTALL) $(INSTALL_TSYM) $(INSTALL_T) $(INSTALL_STATIC) $(INSTALL_DYN) $(INSTALL_SHORT1) $(INSTALL_SHORT2)
	for file in $(FILES_INC); do \
		$(UNINSTALL) $(INSTALL_INC)/$$file; \
		done
	$(LDCONFIG) $(INSTALL_LIB)
	$(RM) -r $(INSTALL_TLIB) $(INSTALL_TSCRIPT)
	$(RMDIR) $(INSTALL_TPACKAGE) $(INSTALL_TEADIR) $(UNINSTALL_DIRS) || :
	@echo "==== Successfully uninstalled Teascript from $(PREFIX) ===="

##############################################################################

clean depend wasm wasm-lib:
	$(MAKE) -C src $@

amalg:
	@echo "==== Building Teascript (amalgamation) ===="
	$(MAKE) -C src amalg
	@echo "==== Successfully built Teascript (amalgamation) ===="

test:
	@$(TEST) util/test.py

.PHONY: all amalg clean depend test wasm wasm-lib

##############################################################################