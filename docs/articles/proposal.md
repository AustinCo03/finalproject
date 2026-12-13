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
