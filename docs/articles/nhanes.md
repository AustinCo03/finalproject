# testosterone, physical activity, and diabetes among adult men

## abstract

I used resampled data from the 2011-2012 National Health and Nutrition
Examination Survey (NHANES) to look into how serum total testosterone
concentrations and recreational physical activity were associated with
the odds of self-reported diabetes among adult men. The 1,721
observations in my analysis represented 1,005 unique men. I proceeded
with both variables in a logistic regression model along with age and
BMI.

I found no clear association between total testosterone and
self-reported diabetes (OR per 100 ng/dL increase = 0.927, 95% CI
\[0.837, 1.027\]). Men who reported engaging in moderate or vigorous
recreational activity had lower estimated odds of reporting diabetes
than those who did not (OR = 0.632, 95% CI \[0.452, 0.883\]). However,
after restricting the analysis to one observation per individual, the
estimated OR for physical activity increased to 0.834 (95% CI \[0.555,
1.251\]). The estimate for testosterone changed very little, while the
strength of the association for physical activity depended on how
repeated observations were dealt with.

## background and motivation

In their analysis of NHANES III, Selvin et al. ([2007](#ref-Selvin2007))
found that lower concentrations of free and bioavailable testosterone
were associated with higher odds of diabetes among men. What I found
particularly interesting was that the authors found no clear association
between *total* testosterone and diabetes (after accounting for age,
race/ethnicity, and adiposity).

Additionally, previous research has identified an association between
higher levels of physical activity and a lower incidence of type 2
diabetes ([Smith et al. 2016](#ref-Smith2016)).

So, my question of interest in terms of the variables of the dataset is:

“Among adult men, how are serum total testosterone concentrations and
recreational physical activity jointly associated with the odds of
self-reported diabetes after accounting for age and BMI?”

## data and data “engineering”

The CDC’s National Center for Health Statistics conducts
[NHANES](https://www.cdc.gov/nchs/nhanes/about/index.html). Participants
answer questions about their health and have a physical examination as
well as laboratory testing. I used the resampled `NHANES` dataset from
the [NHANES R package](https://cran.r-project.org/package=NHANES)
(version 2.1.4), which contains 10,000 observations from the 2009-2010
and 2011-2012 survey cycles.

Code

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`dplyr`](https://dplyr.tidyverse.org)`)`\
[`library`](https://rdrr.io/r/base/library.html)`(`[`ggplot2`](https://ggplot2.tidyverse.org)`)`\
[`data`](https://rdrr.io/r/utils/data.html)`(``"NHANES"``, package ``=`` ``"NHANES"``)`

I chose to restrict the dataset to men 18 years of age or older and
selected the following variables of interest.

- `Diabetes` indicates whether a participant reported being told by a
  health professional that he had diabetes. (note: this does not
  distinguish between *types* of diabetes)
- `Testosterone` is the total serum testosterone concentration in ng/dL.
- `PhysActive` indicates whether a participant reported engaging in
  “moderate or vigorous recreational activity”, including sports and
  exercise (someone who answered “No” may still be physically active at
  work).
- `Age` is recorded in years, with participants 80 years or older
  recorded as 80.
- `BMI` is body mass index in $`kg/m^2`$.

Code

\
`# existence of testosterone measurements (by survey cycle)`\
`men`` ``<-`` ``NHANES`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(``Gender`` ``==`` ``"male"``, ``Age`` ``>=`` ``18``)`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``ID``, ``SurveyYr``, ``Age``, ``BMI``, ``Testosterone``, ``PhysActive``, ``Diabetes``)`\
\
`men`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``SurveyYr``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    observations ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    with_testosterone ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``Testosterone``)``)`\
`  ``)`

    # A tibble: 2 × 3
      SurveyYr observations with_testosterone
      <fct>           <int>             <int>
    1 2009_10          1835                 0
    2 2011_12          1851              1730

From the above output, we see that none of the 1,835 observations from
2009-2010 have a recorded testosterone measurement. Seeing as this
variable was only available in 2011-2012, I will restrict the remainder
of my analysis to 2011-2012.

### missing data and repeats

Code

\
`men_2011`` ``<-`` ``men`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(``SurveyYr`` ``==`` ``"2011_12"``)`` `\
\
`# num missing vals for each var`\
[`colSums`](https://rdrr.io/r/base/colSums.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``men_2011``)``)`

              ID     SurveyYr          Age          BMI Testosterone   PhysActive
               0            0            0            9          121            0
        Diabetes
               0 

Code

\
`# keep observs w/ complete info`\
`nhanes_final`` ``<-`` ``men_2011`` ``|>`\
`  ``tidyr``::`[`drop_na`](https://tidyr.tidyverse.org/reference/drop_na.html)`(``)`\
\
`nhanes_final`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    observations ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    unique_ids ``=`` `[`n_distinct`](https://dplyr.tidyverse.org/reference/n_distinct.html)`(``ID``)``,`\
`    diabetes ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``Diabetes`` ``==`` ``"Yes"``)``,`\
`    pct_diabetes ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(``100`` ``*`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``Diabetes`` ``==`` ``"Yes"``)``, ``1``)`\
`  ``)`

      observations unique_ids diabetes pct_diabetes
    1         1721       1005      186         10.8

Of the 1,851 observations from 2011-2012, 121 were missing testosterone
and 9 were missing BMI. This left 1,721 observations, of which 186
(10.8%) had a reported diabetes diagnosis.

If you look at the number of unique IDs, these 1,721 observations only
represent 1,005 men. Some men appear more than once because the authors
of the R package resampled the data to account for the oversampling of
certain groups in NHANES. I ended up keeping these observations in the
summaries below. As a result, the percentages describe the *resampled
dataset* and should be interpreted cautiously if there are any attempts
at generalization.

## exploratory data analysis

### participant characteristics by diabetes status

Code

\
`nhanes_final`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``Diabetes``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    n ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    median_age ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``Age``)``,`\
`    median_bmi ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``BMI``)``,`\
`    median_T ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(`[`median`](https://rdrr.io/r/stats/median.html)`(``Testosterone``)``, ``1``)``,`\
`    pct_active ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(``100`` ``*`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``PhysActive`` ``==`` ``"Yes"``)``, ``1``)`\
`  ``)`

    # A tibble: 2 × 6
      Diabetes     n median_age median_bmi median_T pct_active
      <fct>    <int>      <dbl>      <dbl>    <dbl>      <dbl>
    1 No        1535         43       27.8      394       58.1
    2 Yes        186         60       30.2      326       37.1

Men who reported having diabetes tended to have lower median
testosterone concentration (326 vs. 394 ng/dL) and higher median BMI
(30.2 vs. 27.8 $`kg/m^2`$). Additionally, 37.1% reported engaging in
moderate or vigorous recreational activity, compared with 58.1% of those
who did not report having diabetes. This led me to wonder if the
difference in median testosterone would appear within both activity
groups.

### testosterone and physical activity

Code

\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``nhanes_final``, `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``PhysActive``, y ``=`` ``Testosterone``, fill ``=`` ``Diabetes``)``)`` ``+`\
`  `[`geom_boxplot`](https://ggplot2.tidyverse.org/reference/geom_boxplot.html)`(``outlier.alpha ``=`` ``0.4``)`` ``+`\
`  `[`scale_fill_manual`](https://ggplot2.tidyverse.org/reference/scale_manual.html)`(``values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"No"`` ``=`` ``"blue"``, ``"Yes"`` ``=`` ``"red"``)``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(`\
`    x ``=`` ``"reported moderate or vigorous recreational activity"``,`\
`    y ``=`` ``"total testosterone (ng/dL)"``,`\
`    fill ``=`` ``"reported diabetes"`\
`  ``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`` ``+`\
`  `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(``legend.position ``=`` ``"bottom"``)`

![](nhanes_files/figure-html/unnamed-chunk-5-1.png)

distribution of total testosterone by self-reported diabetes status
(within each recreational activity group)

In both activity groups, median testosterone concentration was lower
among men who reported having diabetes. However, there was considerable
overlap in the interquartile ranges in both groups.

Code

\
`# prop reporting diabetes w/in each activity group`\
`nhanes_final`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``PhysActive``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    n ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    diabetes ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``Diabetes`` ``==`` ``"Yes"``)``,`\
`    pct_diabetes ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(``100`` ``*`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``Diabetes`` ``==`` ``"Yes"``)``, ``1``)``,`\
`    median_age ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``Age``)``,`\
`    median_bmi ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``BMI``)`\
`  ``)`

    # A tibble: 2 × 6
      PhysActive     n diabetes pct_diabetes median_age median_bmi
      <fct>      <int>    <int>        <dbl>      <dbl>      <dbl>
    1 No           760      117         15.4         51       28.4
    2 Yes          961       69          7.2         41       27.5

Looking at the proportions within each activity group, 7.2% (69/961) of
those who reported recreational activity also reported having diabetes,
compared with 15.4% (117/760) of those who did not report recreational
activity. However, there was also a *10-year difference* in median age
between these groups (41 vs. 51 years). Given the age differences in
both tables, it may be interesting to look into how these comparisons
change after accounting for age and BMI.

## statistical analysis

### logistic regression models

Code

\
`# rescale testosterone`\
`model_data`` ``<-`` ``nhanes_final`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``testosterone_100 ``=`` ``Testosterone`` ``/`` ``100``)`\
\
`# unadjusted mods`\
`m1`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``Diabetes`` ``~`` ``testosterone_100``,`\
`          family ``=`` ``binomial``,`\
`          data ``=`` ``model_data``)`\
\
`m2`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``Diabetes`` ``~`` ``PhysActive``,`\
`          family ``=`` ``binomial``,`\
`          data ``=`` ``model_data``)`\
\
`# adjusted mod`\
`m3`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``Diabetes`` ``~`` ``testosterone_100`` ``+`` ``PhysActive`` ``+`` ``Age`` ``+`` ``BMI``,`\
`          family ``=`` ``binomial``,`\
`          data ``=`` ``model_data``)`\
\
[`summary`](https://rdrr.io/r/base/summary.html)`(``m1``)`

    Call:
    glm(formula = Diabetes ~ testosterone_100, family = binomial,
        data = model_data)

    Coefficients:
                     Estimate Std. Error z value Pr(>|z|)
    (Intercept)      -1.17798    0.19726  -5.972 2.35e-09 ***
    testosterone_100 -0.24438    0.05081  -4.810 1.51e-06 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    (Dispersion parameter for binomial family taken to be 1)

        Null deviance: 1178.8  on 1720  degrees of freedom
    Residual deviance: 1153.2  on 1719  degrees of freedom
    AIC: 1157.2

    Number of Fisher Scoring iterations: 5

Code

\
[`summary`](https://rdrr.io/r/base/summary.html)`(``m2``)`

    Call:
    glm(formula = Diabetes ~ PhysActive, family = binomial, data = model_data)

    Coefficients:
                  Estimate Std. Error z value Pr(>|z|)
    (Intercept)    -1.7040     0.1005 -16.953  < 2e-16 ***
    PhysActiveYes  -0.8554     0.1604  -5.334  9.6e-08 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    (Dispersion parameter for binomial family taken to be 1)

        Null deviance: 1178.8  on 1720  degrees of freedom
    Residual deviance: 1149.2  on 1719  degrees of freedom
    AIC: 1153.2

    Number of Fisher Scoring iterations: 5

Code

\
[`summary`](https://rdrr.io/r/base/summary.html)`(``m3``)`

    Call:
    glm(formula = Diabetes ~ testosterone_100 + PhysActive + Age +
        BMI, family = binomial, data = model_data)

    Coefficients:
                      Estimate Std. Error z value Pr(>|z|)
    (Intercept)      -6.902689   0.699107  -9.874  < 2e-16 ***
    testosterone_100 -0.075971   0.052209  -1.455  0.14563
    PhysActiveYes    -0.458915   0.170709  -2.688  0.00718 **
    Age               0.053037   0.005577   9.510  < 2e-16 ***
    BMI               0.084951   0.014512   5.854  4.8e-09 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    (Dispersion parameter for binomial family taken to be 1)

        Null deviance: 1178.80  on 1720  degrees of freedom
    Residual deviance:  999.73  on 1716  degrees of freedom
    AIC: 1009.7

    Number of Fisher Scoring iterations: 6

### odds ratios and confidence intervals

Code

\
`# unadjusted testosterone`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``OR ``=`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``m1``)``, `[`confint.default`](https://rdrr.io/r/stats/confint.html)`(``m1``)``)``)``, ``3``)`

                        OR 2.5 % 97.5 %
    (Intercept)      0.308 0.209  0.453
    testosterone_100 0.783 0.709  0.865

Code

\
`# unadjusted physical activity`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``OR ``=`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``m2``)``, `[`confint.default`](https://rdrr.io/r/stats/confint.html)`(``m2``)``)``)``, ``3``)`

                     OR 2.5 % 97.5 %
    (Intercept)   0.182 0.149  0.222
    PhysActiveYes 0.425 0.310  0.582

Code

\
`# adjusted mod`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``OR ``=`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``m3``)``, `[`confint.default`](https://rdrr.io/r/stats/confint.html)`(``m3``)``)``)``, ``3``)`

                        OR 2.5 % 97.5 %
    (Intercept)      0.001 0.000  0.004
    testosterone_100 0.927 0.837  1.027
    PhysActiveYes    0.632 0.452  0.883
    Age              1.054 1.043  1.066
    BMI              1.089 1.058  1.120

From the output, we see that both testosterone concentrations and
physical activity were *negatively* associated with the odds of
self-reported diabetes in their respective unadjusted models.
Specifically, a 100 ng/dL increase in testosterone concentration was
associated with approximately 21.7% lower odds of diabetes (OR = 0.783,
95% CI \[0.709, 0.865\]). Additionally, men who reported engaging in
moderate or vigorous recreational activity had approximately 57.5% lower
odds of diabetes compared with those who did not (OR = 0.425, 95% CI
\[0.310, 0.582\]).

However, after adjusting for testosterone and physical activity (as well
as accounting for age and BMI) both associations were considerably
attenuated. The estimated OR associated with a 100 ng/dL increase in
testosterone rose to 0.927 (95% CI \[0.837, 1.027\]), and was *no longer
statistically significant* at the 0.05 significance level. This finding
is consistent with that of Selvin et al. ([2007](#ref-Selvin2007)), who
also found no statistically significant association between total
testosterone concentrations and diabetes after adjustment.

Conversely, physical activity remained statistically significant
following adjustment (OR = 0.632, 95% CI \[0.452, 0.883\]). That is,
holding testosterone concentration, age, and BMI constant, men who
reported engaging in moderate or vigorous recreational activity had
approximately 36.8% lower odds of self-reported diabetes compared with
those who did not.

### sensitivity analysis

As mentioned before, the 1,721 observations included only constitute
1,005 unique individuals. Given that logistic regression assumes
independence between observations, the inclusion of repeated
observations has the potential to influence both the estimated
regression coefficients and their corresponding standard errors.

So, I refit the model, with only one observation per individual.

Code

\
`# unique individuals`\
`model_unique`` ``<-`` ``model_data`` ``|>`\
`  `[`distinct`](https://dplyr.tidyverse.org/reference/distinct.html)`(``ID``, .keep_all ``=`` ``TRUE``)`\
\
[`nrow`](https://rdrr.io/r/base/nrow.html)`(``model_unique``)`

    [1] 1005

Code

\
`# refit adjusted model`\
`m4`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``Diabetes`` ``~`` ``testosterone_100`` ``+`` ``PhysActive`` ``+`` ``Age`` ``+`` ``BMI``,`\
`          family ``=`` ``binomial``,`\
`          data ``=`` ``model_unique``)`\
\
[`summary`](https://rdrr.io/r/base/summary.html)`(``m4``)`

    Call:
    glm(formula = Diabetes ~ testosterone_100 + PhysActive + Age +
        BMI, family = binomial, data = model_unique)

    Coefficients:
                      Estimate Std. Error z value Pr(>|z|)
    (Intercept)      -6.440032   0.846999  -7.603 2.89e-14 ***
    testosterone_100 -0.084788   0.063502  -1.335    0.182
    PhysActiveYes    -0.181940   0.207256  -0.878    0.380
    Age               0.052537   0.006511   8.069 7.08e-16 ***
    BMI               0.073163   0.017834   4.102 4.09e-05 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    (Dispersion parameter for binomial family taken to be 1)

        Null deviance: 754.87  on 1004  degrees of freedom
    Residual deviance: 646.43  on 1000  degrees of freedom
    AIC: 656.43

    Number of Fisher Scoring iterations: 5

Code

\
`# comp adjusted ORs`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  original ``=`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`coef`](https://rdrr.io/r/stats/coef.html)`(``m3``)``)``,`\
`  unique ``=`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`coef`](https://rdrr.io/r/stats/coef.html)`(``m4``)``)`\
`)``, ``3``)`

                     original unique
    (Intercept)         0.001  0.002
    testosterone_100    0.927  0.919
    PhysActiveYes       0.632  0.834
    Age                 1.054  1.054
    BMI                 1.089  1.076

Code

\
`# CIs for sensitivity model`\
[`round`](https://rdrr.io/r/base/Round.html)`(`[`exp`](https://rdrr.io/r/base/Log.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``OR ``=`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``m4``)``, `[`confint.default`](https://rdrr.io/r/stats/confint.html)`(``m4``)``)``)``, ``3``)`

                        OR 2.5 % 97.5 %
    (Intercept)      0.002 0.000  0.008
    testosterone_100 0.919 0.811  1.040
    PhysActiveYes    0.834 0.555  1.251
    Age              1.054 1.041  1.067
    BMI              1.076 1.039  1.114

Restriction seemed to have relatively little impact on the estimated
associations between testosterone concentration, age, BMI, and the odds
of self-reported diabetes. The estimated OR associated with a 100 ng/dL
increase in testosterone concentration decreased slightly from 0.927 to
0.919 (95% CI \[0.811, 1.040\]).

However, the estimated association between physical activity and
diabetes was considerably attenuated. The estimated OR increased from
0.632 to 0.834 (95% CI \[0.555, 1.251\]), and so the association is no
longer statistically significant (p = 0.380). Additionally, the
confidence intervals for all four variables widened following the
exclusion of repeated observations.

Something I believe is worth nothing, is that the original dataset was
resampled to account for the oversampling of certain subpopulations.
Thus, removing repeated observations also changes the relative
representation of individuals in the dataset, but this is of course
speculation.

### predicted probabilities

To better visualize the estimated associations, I found the predicted
probability of self-reported diabetes across a range of testosterone
concentrations for both physically active and inactive men (holding age
and BMI constant at their respective sample medians).

Code

\
`# dataset for predictions`\
`pred_data`` ``<-`` `[`expand.grid`](https://rdrr.io/r/base/expand.grid.html)`(`\
`  testosterone_100 ``=`` `[`seq`](https://rdrr.io/r/base/seq.html)`(``1``, ``8``, by ``=`` ``0.1``)``,`\
`  PhysActive ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"No"``, ``"Yes"``)``,`\
`  Age ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``model_data``$``Age``)``,`\
`  BMI ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``model_data``$``BMI``)`\
`)`\
\
`# predicted probs from adjusted model`\
`pred_data``$``probability`` ``<-`` `[`predict`](https://rdrr.io/r/stats/predict.html)`(``m3``, newdata ``=`` ``pred_data``,`\
`                                 type ``=`` ``"response"``)`

Code

\
`# viz predicted probs`\
[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(``pred_data``,`\
`       `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``testosterone_100`` ``*`` ``100``,`\
`           y ``=`` ``probability``,`\
`           color ``=`` ``PhysActive``)``)`` ``+`\
`  `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``1``)`` ``+`\
`  `[`scale_color_manual`](https://ggplot2.tidyverse.org/reference/scale_manual.html)`(``values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"No"`` ``=`` ``"red"``,`\
`                                ``"Yes"`` ``=`` ``"blue"``)``)`` ``+`\
`  `[`scale_y_continuous`](https://ggplot2.tidyverse.org/reference/scale_continuous.html)`(``labels ``=`` ``scales``::`[`label_percent`](https://scales.r-lib.org/reference/label_percent.html)`(``)``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(`\
`    title ``=`` ``"predicted probability of self-reported diabetes"``,`\
`    subtitle ``=`` ``"holding age and BMI constant at their sample medians"``,`\
`    x ``=`` ``"total testosterone (ng/dL)"``,`\
`    y ``=`` ``"predicted probability"``,`\
`    color ``=`` ``"physically active"`\
`  ``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`` ``+`\
`  `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(``legend.position ``=`` ``"bottom"``)`

![](nhanes_files/figure-html/unnamed-chunk-12-1.png)

From the visualization, we see that the predicted probability of
self-reported diabetes decreases as testosterone concentrations
increases, for both physically active and inactive men. Additionally,
physically active men have a lower predicted probability of
self-reported diabetes acrosss testosterone concentrations.

For instance, among men aged 46 years with a BMI of 28 $`kg/m^2`$ and a
testosterone concentration of 400 ng/dL, the predicted probability of
self-reported diabetes was approximately 8.4% for physically inactive
men and 5.5% for physically active men. However, given the results of
the sensitivity analysis and the lack of statistical significance
associated with testosterone concentration following adjustment, these
findings should be interpreted with caution.

## discussion

The primary objective of this analysis was to investigate how serum
testosterone concentrations and physical activity were associated with
the odds of self-reported diabetes among adult men. While both variables
exhibited statistically significant *negative* associations with
diabetes status in their respective unadjusted models, the magnitude of
both associations decreased considerably following adjustment for the
other variables of interest.

One finding I found particularly interesting was the attenuation of the
association between testosterone concentration and diabetes status
following adjustment. As mentioned before, these findings are consistent
with those of Selvin et al. ([2007](#ref-Selvin2007)).

While physical activity remained statistically significant in the
adjusted model, the sensitivity analysis suggests that this finding is
sensitive to the inclusion of repeated observations. Thus, I would be
hesitant to draw concrete conclusions regarding the strength of this
association.

## limitations

There are several limitations to consider about this analysis.

- Given the cross-sectional nature of NHANES, temporal relationships
  between the exposures and outcome of interest cannot be established.

- Both diabetes status and physical activity were self-reported,
  potentially introducing misclassification.

- The inclusion of repeated observations may violate the independence
  assumption of logistic regression, potentially resulting in
  underestimated standard errors. Additionally, the use of a resampled
  teaching dataset limits the generalizability of these findings.

- While I accounted for age and BMI, other characteristics (dietary
  habits, smoking status, etc) may also influence the observed
  associations.

## References

Selvin, Elizabeth, Manning Feinleib, Lei Zhang, et al. 2007. “Androgens
and Diabetes in Men: Results from the Third National Health and
Nutrition Examination Survey (NHANES III).” *Diabetes Care* (United
States) 30 (2): 234–38. <https://doi.org/10.2337/dc06-1579>.

Smith, Andrea D., Alessio Crippa, James Woodcock, and Søren Brage. 2016.
“Physical Activity and Incident Type 2 Diabetes Mellitus: A Systematic
Review and Dose-Response Meta-Analysis of Prospective Cohort Studies.”
*Diabetologia* (Germany) 59 (12): 2527–45.
<https://doi.org/10.1007/s00125-016-4079-0>.
