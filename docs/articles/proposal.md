# BST 260 Final Project Proposal

**To:** BST260 Teaching Team, Fall 2026

## Project Proposal

### Dataset 1 - CDC data on waterborne illness (`waterborne`)

The question I would like to start with for the `waterborne` dataset is:
Among reported U.S. foodborne disease outbreaks with an identified food
category, how does IFSAC food category relate to the probability of
having a confirmed etiology? This may change a bit over time, but I
would like this to be the main motivation.

**Possible limitations** To have an ifsac_category, investigators would
need information on the food involved. Outbreaks with less conclusive
investigations may lack both an identified food category and a confirmed
etiology.

If we restrict analysis to outbreaks with known food categories, we
analyze a selected subset of all foodborne outbreaks. This could
influence the relationships observed.

Confounding: Calendar year, state, and outbreak size could be associated
with both food categorization and the likelihood of laboratory
confirmation.

Etiology status: Some outbreaks involve multiple agents or unknown
etiologies.

### Dataset 2 - NHANES data

Previous research using NHANES III has identified an association between
lower concentrations of free and bioavailable testosterone and higher
odds of diabetes among adult men ([Selvin et al.
2007](#ref-Selvin2007)). Additionally, higher levels of physical
activity have been associated with lower incidence of type 2 diabetes
([Smith et al. 2016](#ref-Smith2016)). These findings are what provide
my motivation for investigating how testosterone concentrations and
physical activity are jointly associated with diabetes status.

The question I would like to investigate for `NHANES` is: Among U.S.
adult men, how are serum testosterone concentrations and physical
activity associated with the odds of self-reported diabetes, after
accounting for age, BMI, and other relevant characteristics? Similar to
`waterborne`, this may evolve a bit over time, but this will be my
starting point.

**Possible limitations** The cross-sectional nature of NHANES prevents
establishing temporal relationships between testosterone concentrations,
physical activity, and diabetes status. Second, missing testosterone
measurements and other incomplete observations may reduce the effective
sample size and statistical power. Additionally, diabetes status and
physical activity are self-reported, potentially introducing
misclassification and reporting bias. Finally, although the analysis
will adjust for relevant characteristics, residual confounding may
remain. The use of a resampled NHANES teaching dataset also limits the
generalizability of the findings.

### References

Selvin, Elizabeth, Manning Feinleib, Lei Zhang, et al. 2007. “Androgens
and Diabetes in Men: Results from the Third National Health and
Nutrition Examination Survey (NHANES III).” *Diabetes Care* (United
States) 30 (2): 234–38. <https://doi.org/10.2337/dc06-1579>.

Smith, Andrea D., Alessio Crippa, James Woodcock, and Søren Brage. 2016.
“Physical Activity and Incident Type 2 Diabetes Mellitus: A Systematic
Review and Dose-Response Meta-Analysis of Prospective Cohort Studies.”
*Diabetologia* (Germany) 59 (12): 2527–45.
<https://doi.org/10.1007/s00125-016-4079-0>.
