*******************************************************************************;
* Bundle t001_harmonize_visit8
*
* Exercises the sof_harmonized DATA step from
* scripts/prepare-sof-for-nsrr.sas (the "create harmonized datasets" block).
* The harmonization logic is reproduced verbatim from the repo. Only a small
* sof_all_wo_nmiss sample (standing in for the combined SOF Visit 8 extract
* that the pipeline assembles from the BWH network shares) has been added so
* the recoding, formatting, and nsrr_* variable mapping run in isolation.
*
* Column types follow the SOF data dictionary: v8age / v8bmi / blood-pressure
* and the sleep metrics are numeric, gender / race are numeric codes, and
* v8smok is a character choice variable.
*******************************************************************************;

* Combined Visit 8 extract sample;
data sof_all_wo_nmiss;
  length v8smok $1;
  input sofid v8age gender race v8bmi v8lbpsys v8lbpdia v8smok $
        ahi_a0h3 ahi_a0h3a ahi_a0h4 ahi_a0h4a
        slpprdp ai_all slewake slp_eff slplatp remlaip remlaiip
        timebedp tmstg1p tmstg2p tmstg34p tmremp;
  datalines;
1001 78 1 1 24.1 128 76 0 12.4 9.8 8.1 6.3 372.5 11.2 0 88.4 14.0 62.0 41.0 421.0 7.5 58.2 18.3 16.0
1002 81 1 2 27.6 142 84 1 21.7 17.2 15.3 12.1 350.0 18.6 0 84.1 22.5 70.5 35.5 416.2 9.1 60.0 13.7 17.2
1003 85 1 1 22.3 119 70 0 5.2 3.9 3.1 2.4 401.2 6.1 1 90.2 9.5 88.0 52.0 444.8 5.8 55.4 22.6 16.2
1004 91 1 1 31.0 155 90 1 33.8 28.4 25.1 21.0 318.7 27.3 0 79.6 31.0 60.0 30.0 400.5 12.4 61.1 9.8 18.0
1005 76 1 2 26.4 134 80 0 9.1 7.0 6.2 4.8 380.0 13.5 8 86.0 18.0 75.0 38.0 441.9 8.0 59.3 16.4 17.0
;
run;

*******************************************************************************;
* create harmonized datasets ;
* (verbatim from scripts/prepare-sof-for-nsrr.sas) ;
*******************************************************************************;

data sof_harmonized;
  length nsrrid visit 8.;
  set sof_all_wo_nmiss;

  nsrrid = sofid;
  visit = 8;

*demographics
*age;
*use v8age;
  format nsrr_age 8.2;
  if v8age gt 89 then nsrr_age=90;
  else if v8age le 89 then nsrr_age = v8age;

*age_gt89;
*use v8age;
  format nsrr_age_gt89 $10.;
  if v8age gt 89 then nsrr_age_gt89='yes';
  else if v8age le 89 then nsrr_age_gt89='no';

*sex;
*use gender;
  format nsrr_sex $10.;
  if gender = 1 then nsrr_sex = 'female';
  else if gender = 0 then nsrr_sex = 'male';
  else if gender = . then nsrr_sex = 'not reported';

*race;
*use race;
    format nsrr_race $100.;
  if race = '1' then nsrr_race = 'white';
    else if race = '2' then nsrr_race = 'black or african american';
    else if race = '.' then nsrr_race = 'not reported';

*ethnicity;
*not outputting ethnicity variable;

*anthropometry
*bmi;
*use v8bmi;
  format nsrr_bmi 10.9;
  nsrr_bmi = v8bmi;

*clinical data/vital signs
*bp_systolic;
*use v8lbpsys;
  format nsrr_bp_systolic 8.2;
  nsrr_bp_systolic = v8lbpsys;

*bp_diastolic;
*use v8lbpdia;
  format nsrr_bp_diastolic 8.2;
  nsrr_bp_diastolic = v8lbpdia;

*lifestyle and behavioral health
*current_smoker;
*use v8smok;
  format nsrr_current_smoker $100.;
  if v8smok = '0' then nsrr_current_smoker = 'no';
  else if v8smok = '1' then nsrr_current_smoker = 'yes';
  else if v8smok = . then nsrr_current_smoker = 'not reported';

*polysomnography;
*nsrr_ahi_hp3u;
*use ahi_a0h3;
  format nsrr_ahi_hp3u 8.2;
  nsrr_ahi_hp3u = ahi_a0h3;

*nsrr_ahi_hp3r_aasm15;
*use ahi_a0h3a;
  format nsrr_ahi_hp3r_aasm15 8.2;
  nsrr_ahi_hp3r_aasm15 = ahi_a0h3a;

*nsrr_ahi_hp4u_aasm15;
*use ahi_a0h4;
  format nsrr_ahi_hp4u_aasm15 8.2;
  nsrr_ahi_hp4u_aasm15 = ahi_a0h4;

*nsrr_ahi_hp4r;
*use ahi_a0h4a;
  format nsrr_ahi_hp4r 8.2;
  nsrr_ahi_hp4r = ahi_a0h4a;

*nsrr_ttldursp_f1;
*use slpprdp;
  format nsrr_ttldursp_f1 8.2;
  nsrr_ttldursp_f1 = slpprdp;

*nsrr_phrnumar_f1;
*use ai_all;
  format nsrr_phrnumar_f1 8.2;
  nsrr_phrnumar_f1 = ai_all;

*nsrr_flag_spsw;
*use slewake;
  format nsrr_flag_spsw $100.;
    if slewake = 1 then nsrr_flag_spsw = 'sleep/wake only';
    else if slewake = 0 then nsrr_flag_spsw = 'full scoring';
    else if slewake = 8 then nsrr_flag_spsw = 'unknown';
  else if slewake = . then nsrr_flag_spsw = 'unknown';

*nsrr_ttleffsp_f1;
*use slp_eff;
  format nsrr_ttleffsp_f1 8.2;
  nsrr_ttleffsp_f1 = slp_eff;

*nsrr_ttllatsp_f1;
*use slplatp;
  format nsrr_ttllatsp_f1 8.2;
  nsrr_ttllatsp_f1 = slplatp;

*nsrr_ttlprdsp_s1sr;
*use remlaip;
  format nsrr_ttlprdsp_s1sr 8.2;
  nsrr_ttlprdsp_s1sr = remlaip;

*nsrr_ttldursp_s1s4;
*use remlaiip;
  format nsrr_ttldursp_s1s4 8.2;
  nsrr_ttldursp_s1s4 = remlaiip;

*nsrr_ttlprdbd_f1;
*use timebedp;
  format nsrr_ttlprdbd_f1 8.2;
  nsrr_ttlprdbd_f1 = timebedp;

*nsrr_pctdursp_s1;
*use tmstg1p;
  format nsrr_pctdursp_s1 8.2;
  nsrr_pctdursp_s1 = tmstg1p;

*nsrr_pctdursp_s2;
*use tmstg2p;
  format nsrr_pctdursp_s2 8.2;
  nsrr_pctdursp_s2 = tmstg2p;

*nsrr_pctdursp_s3;
*use tmstg34p;
  format nsrr_pctdursp_s3 8.2;
  nsrr_pctdursp_s3 = tmstg34p;

*nsrr_pctdursp_sr;
*use tmremp;
  format nsrr_pctdursp_sr 8.2;
  nsrr_pctdursp_sr = tmremp;

  keep
    nsrrid
	visit
    nsrr_age
    nsrr_age_gt89
    nsrr_sex
    nsrr_race
    nsrr_bmi
    nsrr_bp_systolic
    nsrr_bp_diastolic
    nsrr_current_smoker
	nsrr_ahi_hp3u
	nsrr_ahi_hp3r_aasm15
	nsrr_ahi_hp4u_aasm15
	nsrr_ahi_hp4r
	nsrr_ttldursp_f1
	nsrr_phrnumar_f1
	nsrr_flag_spsw
	nsrr_ttleffsp_f1
	nsrr_ttllatsp_f1
	nsrr_ttlprdsp_s1sr
	nsrr_ttldursp_s1s4
	nsrr_ttlprdbd_f1
	nsrr_pctdursp_s1
	nsrr_pctdursp_s2
	nsrr_pctdursp_s3
	nsrr_pctdursp_sr
    ;
run;

proc print data=sof_harmonized;
run;
