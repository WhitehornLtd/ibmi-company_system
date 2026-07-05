MODULES += $(STAMP)/empdet \
           $(STAMP)/depts \
           $(STAMP)/employees \
           $(STAMP)/newemp \
           $(STAMP)/mypgm

# --- Service module (nomain, compiled first) ---

$(STAMP)/empdet: qrpglesrc/empdet.sqlrpgle qrpgleref/empdet.rpgleinc | $(OUTDIR) $(STAMP)
	$(RPGC) $(RPGC_FLAGS) --lib $<
	@touch $@

# --- Programs ---

$(STAMP)/mypgm: qrpglesrc/mypgm.pgm.rpgle qrpgleref/constants.rpgleinc | $(OUTDIR) $(STAMP)
	$(RPGC) $(RPGC_FLAGS) $<
	@touch $@

$(STAMP)/newemp: qrpglesrc/newemp.pgm.sqlrpgle qrpgleref/constants.rpgleinc | $(OUTDIR) $(STAMP)
	$(RPGC) $(RPGC_FLAGS) $<
	@touch $@

$(STAMP)/employees: qrpglesrc/employees.pgm.sqlrpgle qrpgleref/constants.rpgleinc qrpgleref/empdet.rpgleinc $(STAMP)/empdet | $(OUTDIR) $(STAMP)
	$(RPGC) $(RPGC_FLAGS) $<
	@touch $@

$(STAMP)/depts: qrpglesrc/depts.pgm.sqlrpgle qrpgleref/constants.rpgleinc $(STAMP)/employees $(STAMP)/newemp $(STAMP)/empdet | $(OUTDIR) $(STAMP)
	$(RPGC) $(RPGC_FLAGS) --screen $(SCREEN) $<
	@touch $@
