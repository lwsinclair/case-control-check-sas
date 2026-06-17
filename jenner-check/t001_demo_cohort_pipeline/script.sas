/* Derived from demo/SAS-demo-code.sas — the case/control cohort-construction
   pipeline that the %case_control_check demo runs on sashelp.baseball.
   The %case_control_check tracking calls are omitted here so the bundle
   exercises the dataset-building DATA and PROC SQL steps on their own. */

/* Create population dataset */
data population_dtset(keep=Name Team nAtBat YrMajor League Division Position salary);
	set sashelp.baseball;
	where nAtBat >= 200;
run;

/* Create case dataset from population dataset */
data case_dtset;
	set population_dtset;
	where nAtBat >= 500
	  and YrMajor >= 5;
	is_case = 1; /*Created new variable is_case and assigned value 1 to it*/
run;

/* Create controls dataset who are in the same league, division and plays at
   the same position but times at bat (nAtBat) is less than 500 */
proc sql;
	create table control_dtset as
	select distinct a.*,
		   0 as is_case
	from population_dtset a
		, case_dtset b
		where a.league  = b.league
		  and a.division = b.division
		  and a.Position= b.Position
		  and a.nAtBat < 500
		  and a.name not= b.name
	;
quit;

/* Create cohort */
data cohort_dtset_1;
	set case_dtset
		control_dtset;
run;

/* Remove records with missing salary */
data cohort_dtset;
	set cohort_dtset_1;
	where not missing(salary);
run;

proc print data=cohort_dtset(obs=10);
  var Name Team League Division Position nAtBat is_case salary;
run;

proc freq data=cohort_dtset;
  tables is_case;
run;
