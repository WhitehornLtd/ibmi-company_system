# Company System — REST API build (Triton RPG on the JVM)
#
# Compiles the UNMODIFIED RPG sources to JVM bytecode with rpgc, compiles the
# Java (Javalin) API layer that consumes those classes, and packages a single
# self-contained runnable jar. No RPG source is changed and no business logic is
# reimplemented in Java — the API only calls into the compiled RPG.
#
# Usage:
#   make            Build dist/company-api.jar (self-contained)
#   make run        Compile and start the API from ./out (dev loop)
#   make rpg        Compile only the RPG modules
#   make api        Compile only the Java API layer
#   make clean      Remove build output
#
# Runtime configuration (environment variables):
#   JDBC_URL       jdbc:as400://HOST;libraries=CMPSYS   (Db2 for i with the app schema)
#   JDBC_USER / JDBC_PASSWORD                            (credentials)
#   PORT           listen port (default 7000)
#
# ExtName('DEPARTMENT'/'EMPLOYEE') is resolved offline from qddssrc/*.pf so the
# build needs no database. To resolve against a live catalog instead, set
# JDBC_URL (+ JDBC_USER/JDBC_PASSWORD); rpgc then reads column types from Db2.

RPGC         ?= ./vendor/rpgc
RPG_PKG      ?= ltd.whitehorn.company.rpg
LIBDIR        = vendor/lib
OUTDIR        = out
DISTDIR       = dist
JAR           = $(DISTDIR)/company-api.jar
MAIN_CLASS    = ltd.whitehorn.company.App

# Classpaths. The runtime deps (triton-rpg, jt400, Javalin stack) all live in
# vendor/lib, so one wildcard covers compiling and running the Java layer.
BUILD_CP      = $(OUTDIR):$(LIBDIR)/*
RPGC_CP       = $(LIBDIR)/triton-rpg.jar:$(LIBDIR)/jt400.jar:$(OUTDIR)

RPGC_FLAGS    = --package $(RPG_PKG) \
                --include-path qrpgleref \
                --dds-path qddssrc \
                --output $(OUTDIR) \
                --classpath $(RPGC_CP) \
                --bnddir APP=$(OUTDIR)

# Resolve ExtName against a live catalog when JDBC_URL is provided.
VERIFY_LIBRARY ?= CMPSYS
ifdef JDBC_URL
RPGC_FLAGS    += --verify-jdbc-url "$(JDBC_URL)" --verify-library $(VERIFY_LIBRARY)
endif

.PHONY: all rpg api run clean

all: $(JAR)

# --- RPG: compile the unmodified sources to JVM bytecode ---
# empdet is the nomain service module (bound into EMPLOYEES); compile it first.
rpg: | $(OUTDIR)
	$(RPGC) --lib $(RPGC_FLAGS) qrpglesrc/empdet.sqlrpgle
	$(RPGC)       $(RPGC_FLAGS) qrpglesrc/newemp.pgm.sqlrpgle
	$(RPGC)       $(RPGC_FLAGS) qrpglesrc/employees.pgm.sqlrpgle
	$(RPGC)       $(RPGC_FLAGS) qrpglesrc/depts.pgm.sqlrpgle

# --- API: compile the Java layer against the compiled RPG + vendored libs ---
api: rpg
	javac --release 17 -d $(OUTDIR) -cp "$(BUILD_CP)" apisrc/ltd/whitehorn/company/*.java

# --- Package: one self-contained jar (compiled RPG + API + all runtime deps) ---
$(JAR): api | $(DISTDIR)
	@rm -rf $(DISTDIR)/uber && mkdir -p $(DISTDIR)/uber
	@for j in $(LIBDIR)/*.jar; do \
	  (cd $(DISTDIR)/uber && unzip -oq "$(CURDIR)/$$j" \
	     -x 'META-INF/*.SF' 'META-INF/*.RSA' 'META-INF/*.DSA' 'META-INF/MANIFEST.MF' \
	     >/dev/null 2>&1); \
	done
	@cp -r $(OUTDIR)/. $(DISTDIR)/uber/
	@jar cfe $(JAR) $(MAIN_CLASS) -C $(DISTDIR)/uber .
	@rm -rf $(DISTDIR)/uber
	@echo "built $(JAR)  (run: java -jar $(JAR))"

# --- Run from ./out for the dev loop (uses the vendored classpath) ---
run: api
	java -cp "$(OUTDIR):$(LIBDIR)/*" $(MAIN_CLASS)

$(OUTDIR) $(DISTDIR):
	@mkdir -p $@

clean:
	rm -rf $(OUTDIR) $(DISTDIR)
