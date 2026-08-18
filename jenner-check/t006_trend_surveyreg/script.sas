/* Adapted from Trend_oa_full_ver.sas (westzeroo/trend_thesis_OARA), the
   "Table 2 sub / B-value" trend-regression block (source lines ~1787-1826).
   Converts the character period label back to numeric (period_2), splits
   into pre-pandemic (period_2 in 1..5) and pandemic (period_2 in 5..7)
   windows, then the %surveyreg_model macro -- unmodified from source --
   wraps PROC SURVEYREG per outcome. Source calls it for 14 outcomes in
   each window; this bundle runs 3 representative outcomes (both, a1_b,
   s1_b) for the pre-pandemic window. Input is y15 (the OA prevalence
   dataset with a character period label, per Data_preprocessing_OA_RA.sas
   `length period $4`); this bundle seeds a small y15-shaped mock dataset
   with that same shape. */

data y15;
  length period $4;
  input period $ kstrata psu wt_ind both a1_b s1_b;
  datalines;
1 1 101 0.61 1 1 0
1 1 101 0.55 0 0 1
2 2 102 0.44 1 1 0
2 2 102 0.59 0 0 1
3 1 103 0.62 1 1 1
3 1 103 0.51 0 0 0
4 2 104 0.47 1 1 1
4 2 104 0.53 0 0 0
5 1 105 0.58 1 1 1
5 1 105 0.49 0 0 0
1 2 106 0.39 0 0 1
2 2 106 0.60 1 1 0
;
run;

/*duplication*/
data y25;
set y15;
period_2=input(period, 4.);
run;

data before_pan19 during_pan19;
set y25;
if period_2 in (1 2 3 4 5) then output before_pan19;
if period_2 in (5 6 7) then output during_pan19;
run;

/*before pan*/
%macro surveyreg_model(model_name);
PROC SURVEYreg DATA=before_pan19 NOMCAR;
STRATA kstrata;
CLUSTER PSU;
WEIGHT wt_ind;
MODEL &model_name = period_2 / stb clparm;
RUN;
ods graphics off;
%mend;

%surveyreg_model(both);
%surveyreg_model(a1_b);
%surveyreg_model(s1_b);
