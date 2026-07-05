$(STAMP)/empdet.test: qtestsrc/empdet.test.sqlrpgle qrpgleref/empdet.rpgleinc $(STAMP)/empdet | $(OUTDIR) $(STAMP)
	$(RPGC) $(RPGC_FLAGS) --lib $<
	@touch $@
