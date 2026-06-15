*******************************************************************************;
* Bundle t003_merge_race_aa
*
* Exercises the African-American (race=2) per-visit merge block from
* scripts/prepare-sof-for-nsrr.sas (the "aa" dataset, lines 92-99). The merge,
* the race assignment, and the subsetting IF on the V8FOLALL special missing
* value are reproduced verbatim from the repo. The seven per-visit source
* datasets the MERGE reads have been added inline as small samples, each keyed
* by id and carrying the columns the original keep-lists select.
*******************************************************************************;

* Per-visit source datasets (small samples standing in for the SOF extracts);
data v8aamedhx;
  input id v8ecancr v8estrk v8eheart v8econg v8eohrt v8ehyper v8ediab v8ecopd v8edepr;
  datalines;
1 0 0 1 0 0 1 0 0 0
2 0 1 0 0 0 1 1 0 1
3 0 0 0 0 0 0 0 0 0
;
run;

data v9aavital;
  input id v9sitsys v9sitdia;
  datalines;
1 132 78
2 145 86
3 120 72
;
run;

data v8aaanthro;
  input id v8wght v8hght v8bmi;
  datalines;
1 68.0 160.0 26.6
2 75.5 158.0 30.2
3 60.2 162.5 22.8
;
run;

data v8aademogr;
  input id v8age;
  datalines;
1 79
2 83
3 86
;
run;

data v8aalifestyle;
  input id v8dr30 v8drwk30;
  datalines;
1 0 0
2 1 3
3 0 0
;
run;

data v8aavital;
  input id v8ppls;
  datalines;
1 68
2 72
3 64
;
run;

data v8aaendpt;
  length v8folall 8;
  input id v8folall;
  datalines;
1 3650
2 3120
3 2840
;
run;

*******************************************************************************;
* combined race dataset (verbatim from scripts/prepare-sof-for-nsrr.sas) ;
*******************************************************************************;
data aa;
  merge v8aamedhx v9aavital v8aaanthro v8aademogr v8aalifestyle v8aavital v8aaendpt;
  by id;

  race = 2;

  if V8FOLALL ne .N;
run;

proc print data=aa;
run;
