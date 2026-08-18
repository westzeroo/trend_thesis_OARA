/* Adapted from Prevalence_OA.sas (westzeroo/trend_thesis_OARA) -- Table 2,
   weighted OA prevalence by period, stratified by sex/region/education/
   income/smoking/BMI. Trimmed to the male-only branch (the source repeats
   the identical block for female and both-sexes) plus the shared binary
   recodes that feed it. Original input is y7 (the merged, age/BMI/period
   classified KNHANES panel from Data_preprocessing_OA_RA.sas); this bundle
   seeds a y7-shaped mock dataset with the same columns and runs the recode
   + PROC SURVEYFREQ chain unmodified, for a single analysis period
   (source's `by period;` runs the identical table list once per period). */

data y7;
  input subject age age_gg sex town_t grade ho_incm smoking bmi osteo rheum period kstrata psu wt_ind;
  datalines;
1 27 1 1 1 1 3 1 2 1 0 1 1 101 0.61
1 35 1 1 1 2 2 2 3 0 0 1 1 101 0.55
1 45 2 1 2 3 4 3 2 1 1 1 2 102 0.44
1 52 2 1 1 4 1 1 4 0 0 1 2 102 0.59
1 61 3 1 1 1 3 2 3 1 0 1 1 103 0.62
1 68 3 1 2 2 2 3 2 0 0 1 1 103 0.51
1 30 1 1 1 3 4 1 1 1 1 1 2 104 0.47
1 41 2 1 2 4 1 2 2 0 0 1 2 104 0.53
1 58 2 1 1 2 3 3 3 1 1 1 1 105 0.58
1 65 3 1 1 1 2 1 4 0 0 1 1 105 0.49
0 22 1 1 2 3 4 2 2 0 0 1 2 106 0.39
1 71 3 1 2 1 1 3 1 1 0 1 2 106 0.60
;
run;

/*Binary processing*/
data y8;
set y7;
if grade in (1 2) then grade_1=1;  /*high school or lower education*/
else if grade in (3 4) then grade_1=2; /*college or higher education*/
run;
data y9;
set y8;
if grade_1=. then subject=0;
run;

data y11;
set y9;
if ho_incm in (1 2) then ho_incm_2=1; /*lowest and second quartile*/
else if ho_incm in (3 4) then ho_incm_2=2; /*hird and highest quartile*/
run;

data y12;
set y11;
if smoking in (1 2) then smoking_2=1;  /*smoker or ex-smoker*/
else if smoking in (3 8) then smoking_2=2; /*non-smoker*/
run;

data y13;
set y12;
if bmi in (3 4) then bmi_2=1; /*overweight or obese*/
else if bmi in (1 2 8) then bmi_2=2; /*underweight or normal*/
run;

data y14;
set y13;
run;

/*checking*/
proc freq data=y14;
where subject=1;
table age_gg sex bmi_2 grade grade_1 ho_incm_2 smoking_2 osteo rheum;
run;
data y15;
    set y14;
run;

/*OA prevalence*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 then both=1;
else if subject=1 and sex=1  and osteo=0 then both=0;
run;

/*male*/
/*OA w/ age_g*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and age_gg = 1 then a1_b=1;
else if subject=1 and sex=1  and osteo=0  and age_gg = 1 then a1_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and age_gg = 2 then a2_b=1;
else if subject=1 and sex=1  and osteo=0  and age_gg = 2 then a2_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and age_gg = 3 then a3_b=1;
else if subject=1 and sex=1  and osteo=0 and age_gg = 3 then a3_b=0;
run;

/*OA w/ sex*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and sex=1 then m_b=1;
else if subject=1 and sex=1  and osteo=0 and sex=1 then m_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and sex=2 then w_b=1;
else if subject=1 and sex=1  and osteo=0 and sex=2  then w_b=0;
run;

/*OA w/ region*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and town_t=1 then u_b=1;
else if subject=1 and sex=1  and osteo=0  and town_t=1 then u_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and town_t=2 then r_b=1;
else if subject=1 and sex=1  and osteo=0  and town_t=2 then r_b=0;
run;

/*OA w/ education*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and grade_1=1 then e1_b=1;
else if subject=1 and sex=1  and osteo=0  and grade_1=1 then e1_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and grade_1=2 then e2_b=1;
else if subject=1 and sex=1  and osteo=0  and grade_1=2 then e2_b=0;
run;

/*OA w/ y15*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and ho_incm_2=1 then i1_b=1;
else if subject=1 and sex=1  and osteo=0  and ho_incm_2=1 then i1_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and ho_incm_2=2 then i2_b=1;
else if subject=1 and sex=1  and osteo=0  and ho_incm_2=2 then i2_b=0;
run;

/*OA w/ smoking*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and smoking_2=1 then s1_b=1;
else if subject=1 and sex=1  and osteo=0 and smoking_2=1 then s1_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and smoking_2=2 then s2_b=1;
else if subject=1 and sex=1  and osteo=0 and smoking_2=2 then s2_b=0;
run;

/*OA w/ bmi*/
data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and bmi_2=1 then b1_b=1;
else if subject=1 and sex=1  and osteo=0 and bmi_2=1 then b1_b=0;
run;

data y15;
set y15;
if subject=1 and sex=1  and osteo=1 and bmi_2=2 then b2_b=1;
else if subject=1 and sex=1  and osteo=0 and bmi_2=2 then b2_b=0;
run;

/*Table 2 total prevalence*/
proc sort data=y15;
by period;
run;

proc surveyfreq data=y15 nomcar;
strata kstrata;
cluster psu;
weight wt_ind;
by period;
table
both
a1_b
a2_b
a3_b
m_b
w_b
u_b
r_b
e1_b
e2_b
i1_b
i2_b
s1_b
s2_b
b1_b
b2_b
/cl row column;
run;
