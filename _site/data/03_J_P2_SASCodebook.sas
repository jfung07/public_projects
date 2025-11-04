/* Setup */
/* Load in data using the path to the file */
DATA wic466; 
  SET '/home/u49801666/sasuser.v94/itfps466_updated_2023511.sas7bdat';
RUN;

/* Create categorical variable HEI_cat to group HEI scores */
DATA wic466;
	SET wic466;
	IF HEI2015_TOTAL_SCORE <= 50 THEN HEI_cat = 'Poor';
	IF HEI2015_TOTAL_SCORE > 50 AND HEI2015_TOTAL_SCORE <= 80 THEN HEI_cat = 'Needs Improvement';
	IF HEI2015_TOTAL_SCORE > 80 THEN HEI_cat = 'Good';
RUN;

/* Question 1 */
/* Chi-Squared Tests for Independence */
/* Run a Chi-Squared Test for Independence to see if there is an association between cumulate food insecurity and HEI score */
PROC FREQ DATA = wic466;
	TABLE HEI_cat*cumulativeFS / CHISQ EXPECTED DEVIATION NOROW NOCOL NOPERCENT;
RUN;
	

/* Run a Chi-Squared Test for Independence to see if there is an association between the baseline food security score and HEI score */
PROC FREQ DATA = wic466;
	TABLE HEI_cat*SL_FoodSecurity / CHISQ EXPECTED DEVIATION NOROW NOCOL NOPERCENT;
RUN;

/* Run a Chi-Squared Test for Independence to see if there is an association between the 13 month food security score and HEI score */
PROC FREQ DATA = wic466;
	TABLE HEI_cat*RSL_FoodSecurity / CHISQ EXPECTED DEVIATION NOROW NOCOL NOPERCENT;
RUN;

/* Run a Chi-Squared Test for Independence to see if there is an association between the 24 month food security score and HEI score */
PROC FREQ DATA = wic466;
	TABLE HEI_cat*RSL_FoodSecurity24m / CHISQ EXPECTED DEVIATION NOROW NOCOL NOPERCENT;
RUN;


/* Find counts of each type of HEI score category */
PROC FREQ DATA = wic466;
TABLE HEI_cat;
RUN;


/* Question 2 */
/* Run a multinomial logistic regression model to find how cumulative food insecurity affects the healthy index score */
PROC LOGISTIC DATA = wic466;
    CLASS HEI_cat cumulativeFS (REF = "1") / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS / LINK = GLOGIT;
RUN;

/* Stacked Barplots */
PROC SGPLOT DATA = wic466 PCTLEVEL = GROUP;
VBAR cumulativeFS / GROUP = HEI_cat STAT = PERCENT GROUPDISPLAY = STACK SEGLABEL; /* X-axis has cumulativeFS score and each bar is grouped by HEI_cat */
TITLE 'Healthy Eating Index Category by Cumulative Food Score';
XAXIS VALUES = ('1' '2' '3') VALUESDISPLAY = ('Never' 'Two Times' 'Three Times');
RUN;


/* Question 3 */
/* Create two different datasets to group by WIC participation */
DATA yes_wic;
   SET wic466;
   WHERE RSL_ChildWICPartStat24m = 1;
RUN;

DATA no_wic;
   SET wic466;
   WHERE RSL_ChildWICPartStat24m = 2;
RUN;

/* Find counts of each HEI category by WIC participation */
PROC FREQ DATA = yes_wic;
TABLE HEI_cat;
RUN;

PROC FREQ DATA = no_wic;
TABLE HEI_cat;
RUN;

/* Run multinomial logistic models with other variables and covariates */
/* Investigate the interaction effect between ethnicity and cumulative food insecurity on healthy index score */
PROC LOGISTIC DATA = yes_wic; /* Test this effect on WIC participants */
    CLASS HEI_cat cumulativeFS (REF = "1") SL_EthnicityCG (REF = "2") / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS|SL_EthnicityCG / LINK = GLOGIT;
RUN;

PROC LOGISTIC DATA = no_wic; /* Test this effect on non-WIC participants */
    CLASS HEI_cat cumulativeFS (REF = "1") SL_EthnicityCG (REF = "2") / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS|SL_EthnicityCG / LINK = GLOGIT;
RUN;

/* Logistic models with cumulativeFS and ethnicity as predictors, no interaction */
PROC LOGISTIC DATA = yes_wic; /* Test this effect on non-WIC participants */
    CLASS HEI_cat cumulativeFS (REF = "1") SL_EthnicityCG (REF = "2") / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS SL_EthnicityCG / LINK = GLOGIT;
RUN;

PROC LOGISTIC DATA = no_wic; /* Test this effect on non-WIC participants */
    CLASS HEI_cat cumulativeFS (REF = "1") SL_EthnicityCG (REF = "2") / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS SL_EthnicityCG / LINK = GLOGIT;
RUN;

/* Investigate effects of restrictive and pressuring feeding practices */
PROC LOGISTIC DATA = yes_wic; /* Test these effects on WIC participants */
    CLASS HEI_cat cumulativeFS restrictive24m pressuring24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS restrictive24m pressuring24m / LINK = GLOGIT;
RUN;

PROC LOGISTIC DATA = no_wic; /* Test these effects on non-WIC participants */
    CLASS HEI_cat cumulativeFS restrictive24m pressuring24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS restrictive24m pressuring24m / LINK = GLOGIT;
RUN;

PROC LOGISTIC DATA = wic466; /* Test these effects on entire data set */
    CLASS HEI_cat cumulativeFS restrictive24m pressuring24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS restrictive24m pressuring24m / LINK = GLOGIT;
RUN;

/* Investigate effects of repeat expos and monitoring variables */
PROC LOGISTIC DATA = yes_wic; /* Test these effects on WIC participants */
    CLASS HEI_cat cumulativeFS repeatexpos24m monitoring24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS repeatexpos24m monitoring24m / LINK = GLOGIT;
RUN;

PROC LOGISTIC DATA = no_wic; /* Test these effects on non-WIC participants */
    CLASS HEI_cat cumulativeFS repeatexpos24m monitoring24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS repeatexpos24m monitoring24m / LINK = GLOGIT;
RUN;

PROC LOGISTIC DATA = wic466; /* Test these effects on entire data set */
    CLASS HEI_cat cumulativeFS repeatexpos24m monitoring24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS repeatexpos24m monitoring24m / LINK = GLOGIT;
RUN;


/* Run a model with WIC and cumulativeFS as predictors */
PROC LOGISTIC DATA = wic466;
    CLASS HEI_cat cumulativeFS RSL_ChildWICPartStat24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS RSL_ChildWICPartStat24m / LINK = GLOGIT;
RUN;

/* Run a model with pressuring and cumulativeFS as predictors */
PROC LOGISTIC DATA = wic466;
    CLASS HEI_cat cumulativeFS pressuring24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS pressuring24m / LINK = GLOGIT;
RUN;

/* Run a model with restrictive and cumulativeFS as predictors */
PROC LOGISTIC DATA = wic466;
    CLASS HEI_cat cumulativeFS restrictive24m / PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS restrictive24m / LINK = GLOGIT;
RUN;

/* Run a model with restrictive, pressuring, WIC, and cumulativeFS as predictors */
PROC LOGISTIC DATA = wic466;
    CLASS HEI_cat cumulativeFS restrictive24m pressuring24m RSL_ChildWICPartStat24m/ PARAM = REFERENCE;
    MODEL HEI_cat = cumulativeFS restrictive24m pressuring24m RSL_ChildWICPartStat24m/ LINK = GLOGIT;
RUN;

/* Run a model with Covariates among WIC Participants */
PROC LOGISTIC DATA=yes_wic;
   CLASS  SL_EthnicityCG SL_MomMaritalStatus SL_Poverty2013s  SL_AgeatBirth_CG/ PARAM = REFERENCE;
   MODEL HEI_Cat = SL_EthnicityCG SL_MomMaritalStatus SL_Poverty2013s  SL_AgeatBirth_CG/ LINK = glogit;
RUN;

/* Run a model with Covariates among non-WIC Participants */
PROC LOGISTIC DATA= no_wic;
   CLASS  SL_EthnicityCG SL_MomMaritalStatus SL_Poverty2013s  SL_AgeatBirth_CG/ PARAM = REFERENCE;
   MODEL HEI_Cat = SL_EthnicityCG SL_MomMaritalStatus SL_Poverty2013s  SL_AgeatBirth_CG/ LINK = glogit;
RUN;