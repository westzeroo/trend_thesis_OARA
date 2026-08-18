/* Adapted from Risk_factors_OA.sas (westzeroo/trend_thesis_OARA) -- overall
   OA risk-factor block. The macro %risk_factor(ref_value, class_variable)
   is unmodified from source and wraps PROC SURVEYLOGISTIC with a
   ref-coded CLASS covariate against the osteo outcome; source calls it
   15 times per period-window (overall / before-pandemic / during-pandemic)
   sweeping age group, sex, region, BMI, education, income, and smoking.
   This bundle keeps the macro and runs the "overall" window for three
   representative covariates (age_gg, sex, smoking_2). Input is y37
   (the full analytic panel after age/BMI/income recodes); this bundle
   seeds a small y37-shaped mock dataset with the columns the macro reads
   (kstrata, psu, wt_total, osteo, age_gg, sex, smoking_2). */

data y37;
  input kstrata psu wt_total osteo age_gg sex smoking_2;
  datalines;
1 101 1.42 1 1 1 1
1 101 1.10 0 1 2 2
2 102 0.98 1 2 1 1
2 102 1.31 0 2 2 2
1 103 1.55 1 3 1 1
1 103 1.20 0 3 2 2
2 104 1.05 0 1 1 2
2 104 1.18 1 1 2 1
1 105 1.62 1 2 1 1
1 105 1.09 0 2 2 2
2 106 0.87 0 3 1 2
2 106 1.35 1 3 2 1
;
run;

/*overall*/
%macro risk_factor(ref_value, class_variable);

PROC SURVEYLogistic data=y37 nomcar;
strata kstrata;
cluster psu;
weight wt_total;
class &class_variable (ref=&ref_value) / param=ref;
model osteo (event='1')=&class_variable;

run;
%mend;

%risk_factor('1', age_gg)
%risk_factor('1', sex)
%risk_factor('1', smoking_2)
