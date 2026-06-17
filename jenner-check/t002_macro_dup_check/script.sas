/* Derived from source/case_control_check.sas — the duplicate-detection step
   the %case_control_check macro performs on cases. The macro sorts by the
   case primary key with NODUPKEY, routes duplicate rows to a dupout dataset,
   then counts them with PROC SQL. Here case_primary_key = name and
   case_definition = (is_case = 1), exercising that logic on sashelp.baseball. */

/* Build a small cohort with an is_case flag (as the demo does) */
data cohort_dtset;
  set sashelp.baseball(keep=Name Team League Division Position nAtBat YrMajor salary);
  where nAtBat >= 200;
  is_case = (nAtBat >= 500 and YrMajor >= 5);
run;

/* Duplicate-detection logic from the macro, verbatim in structure:
   keep one row per primary key, send duplicates to _temp_dups_cases. */
proc sort data=cohort_dtset out=_temp_dups_chk_cases dupout=_temp_dups_cases nodupkey;
  by name;
  where is_case = 1;
run;

proc sql noprint;
  select count(*) into :num_dup_cases from _temp_dups_cases;
quit;

proc print data=_temp_dups_chk_cases(obs=10);
  var Name Team nAtBat is_case;
run;
