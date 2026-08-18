/* Adapted from Data_preprocessing_OA_RA.sas (westzeroo/trend_thesis_OARA).
   The original reads 16 annual KNHANES extracts (HN05_all..HN21_all) via
   LIBNAME WEZE pointing at a local OneDrive folder. We can't ship the survey
   microdata, so this bundle keeps the same column names, recodes, and
   variable-naming steps (BS3_1->smoking, DM2_dg->osteo, DM3_dg->rheum) but
   runs them against two inline mock waves (2020, 2021) shaped like the real
   KNHANES export -- enough to exercise the rename/keep/classify/merge chain
   the thesis pipeline depends on for every downstream table. */

data HN20_all;
  input year psu sex town_t ho_incm educ BS3_1 HE_WT HE_HT HE_WC DM2_dg DM3_dg wt_itvex kstrata age;
  datalines;
2020 101 1 1 3 6 1 78.2 175.1 88.0 0 0 1450.2 1 34
2020 101 2 1 2 5 3 61.4 162.3 74.5 1 0 1320.8 1 58
2020 102 1 2 1 3 1 82.9 170.2 95.1 0 1 980.5 2 66
2020 102 2 2 4 8 8 55.0 158.0 70.2 0 0 1105.6 2 45
2020 103 1 1 3 4 2 90.1 180.4 99.0 1 1 1500.0 1 72
2020 103 2 1 2 7 3 58.3 160.5 71.0 0 0 1290.1 1 29
;
run;

data HN21_all;
  input year psu sex town_t ho_incm educ BS3_1 HE_WT HE_HT HE_WC DM2_dg DM3_dg wt_itvex kstrata age;
  datalines;
2021 201 1 1 4 8 1 76.0 174.0 89.5 0 0 1600.3 3 41
2021 201 2 1 3 6 2 63.2 163.1 75.0 1 0 1410.9 3 63
2021 202 1 2 2 2 3 84.5 171.0 97.2 0 1 1020.7 4 70
2021 202 2 2 1 9 9 52.8 157.2 68.9 0 0 1150.4 4 38
2021 203 1 1 4 5 1 88.0 179.5 98.3 1 1 1550.5 3 75
2021 203 2 1 3 7 2 59.5 161.0 72.4 0 0 1330.0 3 27
;
run;

/* smoking naming */
data HN20_all; set HN20_all; rename BS3_1=smoking; run;
data HN21_all; set HN21_all; rename BS3_1=smoking; run;

/* two diseases naming */
/* rheumatoid arthritis naming(rheum) */
data HN20_all; set HN20_all; rename DM3_dg=rheum; run;
data HN21_all; set HN21_all; rename DM3_dg=rheum; run;
/* osteoarthritis naming(osteo) */
data HN20_all; set HN20_all; rename DM2_dg=osteo; run;
data HN21_all; set HN21_all; rename DM2_dg=osteo; run;

/* columns extract */
data HN20_all;
set HN20_all;
keep year age psu sex town_t ho_incm educ smoking HE_WT HE_HT HE_WC osteo rheum wt_itvex kstrata;
run;

data HN21_all;
set HN21_all;
keep year age psu sex town_t ho_incm educ smoking HE_WT HE_HT HE_WC osteo rheum wt_itvex kstrata;
run;

/* education classify (2020/2021 use the same 9-level -> 5-grade scheme as the source) */
data educ_20;
set HN20_all;
if educ=1 then grade=1;
else if educ=2 then grade=1;
else if educ=3 then grade=1;
else if educ=4 then grade=2;
else if educ=5 then grade=3;
else if educ=6 then grade=4;
else if educ=7 then grade=4;
else if educ=8 then grade=4;
else grade=5;
run;

data educ_21;
set HN21_all;
if educ=1 then grade=1;
else if educ=2 then grade=1;
else if educ=3 then grade=1;
else if educ=4 then grade=2;
else if educ=5 then grade=3;
else if educ=6 then grade=4;
else if educ=7 then grade=4;
else if educ=8 then grade=4;
else grade=5;
run;

/* smoking classify */
data smoking_20;
set educ_20;
if smoking=1 then smoking=1;
else if smoking=2 then smoking=1;
else if smoking=3 then smoking=2;
else if smoking=8 then smoking=3;
else if smoking=9 then smoking=3;
else if smoking="" then smoking=8;
else smoking=8;
run;

data smoking_21;
set educ_21;
if smoking=1 then smoking=1;
else if smoking=2 then smoking=1;
else if smoking=3 then smoking=2;
else if smoking=8 then smoking=3;
else if smoking=9 then smoking=3;
else if smoking="" then smoking=8;
else smoking=8;
run;

/* merge smoking datas */
data y;
set smoking_20 smoking_21;
run;

proc freq data=y;
table osteo rheum;
run;

/* disease classify */
data y;
set y;
if osteo=1 then osteo=1;
if osteo in (0 8 9) then osteo=0;
if osteo=. then osteo=0;
run;

data y;
set y;
if rheum=1 then rheum=1;
if rheum in (0 8 9) then rheum=0;
if rheum=. then rheum=0;
run;

proc freq data=y;
table osteo rheum;
run;

/* age classify */
data y3;
set y;
if 19 <= age =< 29 then age_g=1;
else if 30 =< age =< 39 then age_g=2;
else if 40 =< age =< 49 then age_g=3;
else if 50 =< age =< 59 then age_g=4;
else if 60 =< age =< 69 then age_g=5;
else if 70 =< age =< 79 then age_g=6;
else if 80 =< age then age_g=7;
run;

/* bmi classify */
data y3;
set y3;
he_bmi=(HE_WT/(HE_HT*HE_HT))*10000;
run;

data y3;
set y3;
if 0< he_bmi <18.5 then bmi=1; /* Underweight */
else if 18.5<= he_bmi < 23 then bmi=2; /* Normal weight and overweight */
else if 23<= he_bmi < 25 then bmi=3; /* Normal weight and overweight */
else if 25<= he_bmi then bmi=4; /* Obesity */
else bmi=8; /* Unknown */
run;

proc freq data=y3;
table bmi;
run;

proc freq data=y3;
table year age_g psu sex town_t ho_incm grade bmi smoking osteo rheum wt_itvex kstrata;
run;
