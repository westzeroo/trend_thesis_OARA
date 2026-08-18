/* Adapted from Baselinechar_OA_RA.sas (westzeroo/trend_thesis_OARA) -- Table 1,
   the weighted baseline-characteristics table. The original runs against y7,
   the fully preprocessed 2005-2021 KNHANES panel (16 merged annual waves,
   the output of Data_preprocessing_OA_RA.sas). We can't ship that panel, so
   this bundle seeds a small y7-shaped mock dataset with the same columns
   (period, age_g, sex, town_t, bmi, grade, ho_incm, smoking, subject,
   kstrata, psu, wt_total) the thesis derives, and runs the exact
   PROC SURVEYFREQ calls unmodified -- both the period-crossed detail table
   and the direct-total table, weighted and unweighted. All rows share
   subject=1 (source's analytic-subject inclusion flag) so `by subject;`
   runs as source intends it for the analytic sample. */

data y7;
  input subject period age_g sex town_t bmi grade ho_incm smoking kstrata psu wt_total;
  datalines;
1 1 1 1 1 2 1 3 1 1 101 1.42
1 1 2 2 1 3 2 2 2 1 101 1.10
1 2 3 1 2 2 3 4 3 2 102 0.98
1 2 4 2 2 4 1 1 1 2 102 1.31
1 3 5 1 1 1 4 3 2 1 103 1.55
1 3 6 2 1 2 2 2 3 1 103 1.20
1 4 1 1 2 3 3 4 1 2 104 1.05
1 4 2 2 2 2 1 1 2 2 104 1.18
1 5 3 1 1 4 4 3 3 1 105 1.62
1 5 4 2 1 1 2 2 1 1 105 1.09
1 6 5 1 2 2 3 4 2 2 106 0.87
1 6 6 2 2 3 1 1 3 2 106 1.35
;
run;

/* arrangement by subject */
proc sort data=y7;
by subject;
run;

/* Table1 detailed weighted(period) */
proc surveyfreq data=y7 nomcar;
strata kstrata;
cluster psu;
weight  wt_total;
by subject;
table
period*age_g
period*sex
period*town_t
period*bmi
period*grade
period*ho_incm
period*smoking / cl row column;
run;

/* Table1 weighted(nonperiod, direct total) */
proc surveyfreq data=y7 nomcar;
strata kstrata;
cluster psu;
weight  wt_total;
by subject;
table
period
age_g
sex
town_t
bmi
grade
ho_incm
smoking / cl row column;
run;

/* Table1 detail crude */
proc sort data=y7;
by subject;
run;

proc surveyfreq data=y7 nomcar;
by subject;
table
period*age_g
period*sex
period*town_t
period*bmi
period*grade
period*ho_incm
period*smoking / cl row column;
run;

/* Table1 crude total */
proc surveyfreq data=y7 nomcar;
by subject;
table
period
age_g
sex
town_t
bmi
grade
ho_incm
smoking / cl row column;
run;
