/* Adapted from Odds_ratio_OA.sas (westzeroo/trend_thesis_OARA) -- Table 3,
   period-over-period OA odds ratios. The original macro %logistic_model
   is redefined per adjacent period-pair (c1..c6) and called once per
   covariate; this bundle keeps the macro and calling pattern unmodified
   and runs it for period-pair c1 (period in (1,2)) against the "both"
   and two representative covariate outcomes (a1_b, s1_b), which is
   structurally identical to the other five pairs and every other
   covariate call in source. Input is y15 (the prevalence-stage dataset
   from Prevalence_OA.sas); this bundle seeds a small y15-shaped mock
   dataset with the columns the macro reads (period, kstrata, psu,
   wt_ind, and the *_b binary outcomes). */

data y15;
  input period kstrata psu wt_ind both a1_b s1_b;
  datalines;
1 1 101 0.61 1 1 0
1 1 101 0.55 0 0 1
1 2 102 0.44 1 . 0
2 2 102 0.59 0 0 1
2 1 103 0.62 1 1 1
2 1 103 0.51 0 0 0
1 2 104 0.47 1 1 1
2 2 104 0.53 0 0 0
1 1 105 0.58 1 1 1
2 1 105 0.49 0 0 0
1 2 106 0.39 0 0 1
2 2 106 0.60 1 1 0
;
run;

/*period setting*/
data c1 c2 c3 c4 c5 c6 c7;
set y15;
if period in (1 2) then output c1;
if period in (2 3) then output c2;
if period in (3 4) then output c3;
if period in (4 5) then output c4;
if period in (5 6) then output c5;
if period in (6 7) then output c6;
run;

/*period c1*/
%macro logistic_model(model_name);
PROC SURVEYLOGISTIC DATA=c1 NOMCAR;
STRATA kstrata;
CLUSTER PSU;
WEIGHT wt_ind;
CLASS period (ref='1') / param=ref;
MODEL &model_name (event='1') = period;
RUN;
%mend;

%logistic_model(both);
%logistic_model(a1_b);
%logistic_model(s1_b);
