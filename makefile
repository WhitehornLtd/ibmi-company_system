# Company System - rpgc (Triton RPG) build
#
# Compiles RPGLE/SQLRPGLE to JVM bytecode and packages as a JAR.
# Requires: Java 17+, vendor/rpgc, vendor/triton-rpg.jar
#
# Usage:
#   make              Build company-system.jar
#   make run          Build and launch (entry point: DEPTS)
#   make test         Compile test module
#   make clean        Remove build artifacts
#
# Compile-time catalog verification against Db2 for i.
# Override with: make JDBC_URL=jdbc:as400://host JDBC_USER=... JDBC_PASSWORD=...
VERIFY_LIBRARY       ?= RPGC

RPGC_JAR   ?= vendor/rpgc
RPGC       = java -cp $(RPGC_JAR):vendor/jt400.jar ltd.whitehorn.rpg.compiler.Main
RUNTIME    = vendor/triton-rpg.jar
OUTDIR     = out
DISTDIR    = dist
JAR        = $(DISTDIR)/company-system.jar
MAIN_CLASS = DEPTS
STAMP      = .build

SCREEN     = ltd.whitehorn.rpg.handler.GuiScreenHandler

RPGC_FLAGS = --include-path qrpgleref \
             --dds-path qddssrc \
             --output $(OUTDIR) \
             --screen-title "IBM i Company System" \
             --classpath $(RUNTIME):$(OUTDIR):vendor/jt400.jar

ifdef JDBC_URL
RPGC_FLAGS += --verify-jdbc-url "$$JDBC_URL" \
              --verify-jdbc-user "$$JDBC_USER" \
              --verify-jdbc-password "$$JDBC_PASSWORD"
ifdef VERIFY_LIBRARY
RPGC_FLAGS += --verify-library $(VERIFY_LIBRARY)
endif
endif

MODULES =

all: $(JAR)

include Rules.mk

# --- Directories ---

$(OUTDIR) $(DISTDIR) $(STAMP):
	mkdir -p $@

# --- Package ---

$(JAR): $(MODULES) | $(DISTDIR)
	cp $(RUNTIME) $(DISTDIR)/
	jar cfe $@ $(MAIN_CLASS) -C $(OUTDIR) .

# --- Run ---

run: $(JAR)
	java -cp $<:$(RPGC_JAR):vendor/jt400.jar $(MAIN_CLASS)

# --- Test ---

test: $(STAMP)/empdet.test

# --- Clean ---

clean:
	rm -rf $(OUTDIR) $(DISTDIR) $(STAMP)

.PHONY: all clean test run
