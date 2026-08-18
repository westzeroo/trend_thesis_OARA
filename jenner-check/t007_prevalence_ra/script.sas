/* Adapted from Prevalence_RA.sas (westzeroo/trend_thesis_OARA) -- the
   both-sexes RA prevalence block (source lines ~322-456), the mirror
   counterpart of Prevalence_OA.sas but for rheumatoid arthritis and
   without the sex filter the OA "male"/"female" blocks apply. Original
   input is y14 (the age/BMI/income/smoking-recoded panel, same stage as
   Prevalence_OA.sas but upstream of the sex split); this bundle seeds a
   small y14-shaped mock dataset with the columns this block reads
   (subject, rheum, age_gg, sex, town_t, grade_1, ho_incm_2, smoking_2,
   bmi_2, kstrata, psu, wt_ind) and runs the recode + weighted
   PROC SURVEYFREQ chain unmodified, for a single analysis period
   (source's `by period;` runs the identical table list once per period). */

data y14;
  input subject rheum age_gg sex town_t grade_1 ho_incm_2 smoking_2 bmi_2 kstrata psu wt_ind;
  datalines;
1 1 1 1 1 1 1 1 1 1 101 0.61
1 0 1 2 1 2 2 2 1 1 101 0.55
1 1 2 1 2 1 1 1 2 2 102 0.44
1 0 2 2 2 2 2 2 2 2 102 0.59
1 1 3 1 1 1 1 1 1 1 103 0.62
1 0 3 2 1 2 2 2 2 1 103 0.51
1 0 1 1 2 1 2 2 1 2 104 0.47
1 1 1 2 2 2 1 1 2 2 104 0.53
1 1 2 1 1 1 1 1 1 1 105 0.58
1 0 2 2 1 2 2 2 2 1 105 0.49
0 0 3 1 2 1 2 2 1 2 106 0.39
1 1 3 2 2 2 1 1 2 2 106 0.60
;
run;

/*both*/
/*RA prevalence*/
data y17;
set y14;
if subject=1 and rheum=1 then both=1;
else if subject=1 and rheum=0 then both=0;
run;

/*RA w/ age_g*/
data y17;
set y17;
if subject=1 and rheum=1 and age_gg = 1 then a1_b=1;
else if subject=1 and rheum=0  and age_gg = 1 then a1_b=0;
run;

data y17;
set y17;
if subject=1 and rheum=1 and age_gg = 2 then a2_b=1;
else if subject=1 and rheum=0  and age_gg = 2 then a2_b=0;
run;

data y17;
set y17;
if subject=1 and rheum=1 and age_gg = 3 then a3_b=1;
else if subject=1 and rheum=0 and age_gg = 3 then a3_b=0;
run;

/*RA w/ sex*/
data y17;
set y17;
if subject=1 and rheum=1 and sex=1 then m_b=1;
else if subject=1 and rheum=0 and sex=1 then m_b=0;
run;

data y17;
set y17;
if subject=1 and rheum=1 and sex=2 then w_b=1;
else if subject=1 and rheum=0 and sex=2  then w_b=0;
run;

/*RA w/ region*/
data y17;
set y17;
if subject=1 and rheum=1 and town_t=1 then u_b=1;
else if subject=1 and rheum=0  and town_t=1 then u_b=0;
run;

data y17;
set y17;
if subject=1 and rheum=1 and town_t=2 then r_b=1;
else if subject=1 and rheum=0  and town_t=2 then r_b=0;
run;

/*RA w/ education*/
data y17;
set y17;
if subject=1 and rheum=1 and grade_1=1 then e1_b=1;
else if subject=1 and rheum=0  and grade_1=1 then e1_b=0;
run;

data y17;
set y17;
if subject=1 and rheum=1 and grade_1=2 then e2_b=1;
else if subject=1 and rheum=0  and grade_1=2 then e2_b=0;
run;

/*RA w/ ho_incm*/
data y17;
set y17;
if subject=1 and rheum=1 and ho_incm_2=1 then i1_b=1;
else if subject=1 and rheum=0  and ho_incm_2=1 then i1_b=0;
run;

data y17;
set y17;
if subject=1  and rheum=1 and ho_incm_2=2 then i2_b=1;
else if subject=1 and rheum=0  and ho_incm_2=2 then i2_b=0;
run;

/*RA w/ smoking*/
data y17;
set y17;
if subject=1 and rheum=1 and smoking_2=1 then s1_b=1;
else if subject=1 and rheum=0 and smoking_2=1 then s1_b=0;
run;

data y17;
set y17;
if subject=1 and rheum=1 and smoking_2=2 then s2_b=1;
else if subject=1 and rheum=0 and smoking_2=2 then s2_b=0;
run;

/*RA w/ bmi*/
data y17;
set y17;
if subject=1 and rheum=1 and bmi_2=1 then b1_b=1;
else if subject=1 and rheum=0 and bmi_2=1 then b1_b=0;
run;

data y17;
set y17;
if subject=1 and rheum=1 and bmi_2=2 then b2_b=1;
else if subject=1 and rheum=0 and bmi_2=2 then b2_b=0;
run;

/*Table 2 total prevalence (single period; source repeats this per period via `by period;`)*/
proc surveyfreq data=y17 nomcar;
strata kstrata;
cluster psu;
weight wt_ind;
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
