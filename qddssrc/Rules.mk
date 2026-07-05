# Display files are consumed by rpgc via --dds-path, not compiled separately.
# These dependencies ensure programs recompile when their display file changes.

$(STAMP)/depts: qddssrc/depts.dspf
$(STAMP)/employees: qddssrc/emps.dspf
$(STAMP)/newemp: qddssrc/nemp.dspf
