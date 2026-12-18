# finalproject

## investigating public health outcomes

**Austin Cortes**

[AustinCo03.github.io/finalproject](https://austinco03.github.io/finalproject/)

BST 260, fall 2026

## overview

The aim of this project is to explore two public health questions using
the “waterborne” and “NHANES” public datasets. With hopes of presenting
an adequate culmination of knowledge gained in the last semester, I
investigate foodborne disease outbreak etiology and the prevalence of
diabetes among adult men.

## 1. foodborne disease outbreaks

For the waterborne dataset, I started with the following question:

“How often do outbreak investigators document a confirmed cause, and
does this differ by food category?”

Here is a brief summary of the findings: Among 5,766 reported U.S.
foodborne outbreaks with a single identified food category from 1998 to
2023, 62.6% had a documented confirmed cause. The odds of confirmation
varied by food category after accounting for year, outbreak size, and
geographic region.

![Unadjusted and adjusted odds ratios for confirmation of an outbreak
cause by food category, with fish as the reference group and 95%
confidence intervals.](reference/figures/outbreak-odds-ratios.png)

Unadjusted and adjusted odds ratios for confirmation of an outbreak
cause by food category, with fish as the reference group and 95%
confidence intervals.

To see the entire analysis, you can direct your attention to [this
page](https://austinco03.github.io/finalproject/articles/waterborne.html).

## 2. testosterone, physical activity, and diabetes

For the NHANES dataset, I started with the following question: “Among
adult men, how are serum testosterone concentrations and physical
activity associated with the odds of self-reported diabetes?”

Here is a brief summary of the findings: Using resampled data from the
2011-2012 National Health and Nutrition Examination Survey (NHANES), I
looked into these associations while accounting for age and BMI.
Following adjustment, I found no statistically significant association
between total testosterone concentrations and self-reported diabetes.
While physical activity remained negatively associated with the odds of
self-reported diabetes, the strength of this association was sensitive
to the inclusion of repeated observations.

![Predicted probability of self-reported diabetes by total testosterone
and recreational activity for men aged 46 with a BMI of
28.](reference/figures/nhanes-predictions.png)

Predicted probability of self-reported diabetes by total testosterone
and recreational activity for men aged 46 with a BMI of 28.

To see the entire analysis, you can direct your attention to [this
page](https://austinco03.github.io/finalproject/articles/nhanes.html).

## relevant links:

- [project
  proposal](https://austinco03.github.io/finalproject/articles/proposal.html)

- [GitHub repository](https://github.com/AustinCo03/finalproject)

## data sources:

- [CDC National Outbreak Reporting System
  (NORS)](https://www.cdc.gov/nors/)

- [National Health and Nutrition Examination Survey
  (NHANES)](https://www.cdc.gov/nchs/nhanes/)
