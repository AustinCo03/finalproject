# Food Category and Etiology Confirmation in U.S. Foodborne Disease Outbreaks

## Abstract

When a foodborne outbreak is reported, how often can investigators
confirm what caused it? I investigated whether the probability of
documenting a confirmed cause differed across food categories using U.S.
outbreak reports from 1998 to 2023. Of the 5,766 outbreaks with a single
food category, 3,610 (62.6%) had at least one confirmed cause. Food
category remained associated with documented confirmation after
accounting for calendar year, outbreak size, and geographic region
($`p < 0.001`$).

Sprouts illustrate how the comparison changed after adjustment.
Investigators documented a confirmed cause in 93.0% of outbreaks
involving sprouts and 78.3% of those involving fish. After adjustment,
the estimated odds ratio for sprouts relative to fish was 0.92 (95% CI
0.30–2.88). The uncertainty in this estimate and the differences in
missing information across categories made individual comparisons more
difficult to interpret.

## Background and Motivation

Among U.S. foodborne outbreaks reported from 2009 to 2015 for which a
single food category could be identified, fish was the most commonly
implicated category ([Dewey-Mattia et al. 2018](#ref-DeweyMattia2018)).
This led me to wonder whether the food category implicated in an
outbreak is also associated with how often investigators are able to
confirm its cause.

Previous research has also shown that states differ in the *types* of
outbreaks they report. For instance, states with lower reporting rates
were less likely to identify the food involved in an outbreak ([White et
al. 2022](#ref-White2022)). Given that my analysis is restricted to
outbreaks with a single identified food category, these differences may
influence which outbreaks are included in my sample.

## Data Source and Preparation

I used the `waterborne` dataset included in the `finalproject` package.
It contains a snapshot of the [CDC National Outbreak Reporting System
(NORS)
data](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data).
Local, state, and territorial health departments report information from
outbreak investigations to the CDC, including the mode of transmission,
suspected or confirmed causes, and number of illnesses ([Dewey-Mattia et
al. 2018](#ref-DeweyMattia2018)). Each observation represents one
reported outbreak, regardless of how many people became ill.

Although the dataset is named `waterborne`, it contains information on
outbreaks involving several different modes of transmission. I used the
food categories defined by the Interagency Food Safety Analytics
Collaboration (IFSAC). Among reported foodborne outbreaks assigned to a
single category, does the probability of documenting a confirmed
etiology (cause) vary by food category?

Code

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`tidyverse`](https://tidyverse.tidyverse.org)`)`\
[`data`](https://rdrr.io/r/utils/data.html)`(``"waterborne"``, package ``=`` ``"finalproject"``)`

I found the following when examining the structure of the dataset.

- The dataset is a list of 66,713 lists, each a reported outbreak.
- There are 23 distinct variables across all observations.
- Even numerical values are stored as character strings.
- Some outbreaks have multiple potential causative agents.

I combined the reports into a single dataset and converted year, month,
and number of illnesses to integers.

Code

\
`# make the dataset that will be used for analysis`\
`outbreaks`` ``<-`` `[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(``waterborne``)`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``id ``=`` ``` `:id` ```, ``primary_mode``, ``ifsac_category``,`\
`    ``etiology_status``, ``etiology``, ``year``, ``month``, ``state``,`\
`    ``illnesses``, ``setting``)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`` ``# make the numerical variables actual numbers`\
`    year ``=`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``year``)``,`\
`    month ``=`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``month``)``,`\
`    illnesses ``=`` `[`as.integer`](https://rdrr.io/r/base/integer.html)`(``illnesses``)`\
`  ``)`\
\
[`head`](https://rdrr.io/r/utils/head.html)`(``outbreaks``)`

    # A tibble: 6 × 10
      id      primary_mode ifsac_category etiology_status etiology  year month state
      <chr>   <chr>        <chr>          <chr>           <chr>    <int> <int> <chr>
    1 row-hy… Water        <NA>           Confirmed       Copper    1971     2 Cali…
    2 row-fp… Water        <NA>           Confirmed       Selenium  1971     6 Alab…
    3 row-nu… Water        <NA>           Confirmed       Hepatit…  1971     6 Arka…
    4 row-vd… Water        <NA>           Suspected       Unknown   1971     6 Miss…
    5 row-g6… Water        <NA>           Suspected       Unknown   1971     6 Oreg…
    6 row-6g… Water        <NA>           Suspected       Unknown   1971     6 Verm…
    # ℹ 2 more variables: illnesses <int>, setting <chr>

## Exploratory Data Analysis

### Dataset Overview

Code

\
`# scope of the dataset`\
`outbreaks`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    n ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    unique_ids ``=`` `[`n_distinct`](https://dplyr.tidyverse.org/reference/n_distinct.html)`(``id``)``,`\
`    earliest_year ``=`` `[`min`](https://rdrr.io/r/base/Extremes.html)`(``year``, na.rm ``=`` ``TRUE``)``,`\
`    latest_year ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``year``, na.rm ``=`` ``TRUE``)`\
`  ``)`

    # A tibble: 1 × 4
          n unique_ids earliest_year latest_year
      <int>      <int>         <int>       <int>
    1 66713      66713          1971        2023

Code

\
`# most common modes`\
`outbreaks`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``primary_mode``, sort ``=`` ``TRUE``)`

    # A tibble: 6 × 2
      primary_mode                                          n
      <chr>                                             <int>
    1 Person-to-person                                  32414
    2 Food                                              24729
    3 Indeterminate/unknown                              5677
    4 Water                                              3106
    5 Animal contact                                      655
    6 Environmental contamination other than food/water   132

Code

\
`# missingness`\
`outbreaks`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`[`across`](https://dplyr.tidyverse.org/reference/across.html)`(`[`everything`](https://tidyselect.r-lib.org/reference/everything.html)`(``)``, ``~`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``.x``)``)``)``)`

    # A tibble: 1 × 10
         id primary_mode ifsac_category etiology_status etiology  year month state
      <int>        <int>          <int>           <int>    <int> <int> <int> <int>
    1     0            0          54708           16338    16338     0     0     0
    # ℹ 2 more variables: illnesses <int>, setting <int>

From the above output, we see that there are 66,713 reported outbreaks
from 1971 to 2023, each with a unique ID number. The most common mode of
transmission is person-to-person (32,414 outbreaks), followed by
foodborne transmission (24,729 outbreaks).

Notably, there is a considerable amount of missing data for
`ifsac_category`. However, this variable is specific to foodborne
outbreaks, so it is not unexpected that a large proportion of these
values are missing. For clarity, I would like to investigate the extent
of missingness among foodborne outbreaks specifically.

### Distribution of Food Categories

Code

\
`# foodborne outbreaks with a recorded IFSAC value`\
`foodborne`` ``<-`` ``outbreaks`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(``primary_mode`` ``==`` ``"Food"``,`\
`         ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``ifsac_category``)``)`\
\
`# dist of food categories`\
`foodborne`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``ifsac_category``, sort ``=`` ``TRUE``)`

    # A tibble: 26 × 2
       ifsac_category          n
       <chr>               <int>
     1 Multiple             5939
     2 Fish                 1067
     3 Beef                  750
     4 Chicken               620
     5 Mollusks              481
     6 Dairy                 398
     7 Pork                  370
     8 N/A                   300
     9 Fruits                287
    10 Vegetable Row Crops   284
    # ℹ 16 more rows

Code

\
`# dist of etiology confirmation statuses`\
`foodborne`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``etiology_status``, sort ``=`` ``TRUE``)`

    # A tibble: 31 × 2
       etiology_status                   n
       <chr>                         <int>
     1 Confirmed                      5784
     2 <NA>                           3026
     3 Suspected                      2692
     4 Suspected;Suspected             200
     5 Confirmed;Confirmed             170
     6 Confirmed;Suspected              33
     7 Suspected;Confirmed              29
     8 Confirmed;Confirmed;Confirmed    21
     9 Confirmed;Confirmed;Suspected     7
    10 Suspected;Suspected;Suspected     7
    # ℹ 21 more rows

Of the 24,729 reported foodborne outbreaks, 12,005 have a non-missing
value for `ifsac_category`. Of these, 5,939 (49.5%) are classified as
`Multiple`, making it difficult to attribute these outbreaks to a single
food category. Additionally, 300 outbreaks are classified as `N/A`.

### Investigation of Etiology Status

Looking at `etiology_status`, we can see that some outbreaks have
multiple suspected or confirmed causative agents. I therefore needed to
define confirmation at the outbreak level.

Code

\
`# just outbreaks with a single food category`\
`foodborne_single`` ``<-`` ``foodborne`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(``!``ifsac_category`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"Multiple"``, ``"N/A"``)``)`\
\
`# etiology status`\
`foodborne_single`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``etiology_status``, sort ``=`` ``TRUE``)`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``)`

    # A tibble: 27 × 2
       etiology_status                                                             n
       <chr>                                                                   <int>
     1 Confirmed                                                                3434
     2 Suspected                                                                1103
     3 <NA>                                                                      975
     4 Confirmed;Confirmed                                                        96
     5 Suspected;Suspected                                                        73
     6 Confirmed;Suspected                                                        23
     7 Confirmed;Confirmed;Confirmed                                              15
     8 Suspected;Confirmed                                                        13
     9 Suspected;Suspected;Suspected                                               5
    10 Confirmed;Confirmed;Suspected                                               4
    11 Confirmed;Confirmed;Confirmed;Confirmed                                     3
    12 Confirmed;Confirmed;Confirmed;Confirmed;Confirmed;Confirmed                 3
    13 Confirmed;Suspected;Suspected                                               3
    14 Suspected;Confirmed;Confirmed                                               2
    15 Suspected;Confirmed;Suspected                                               2
    16 Confirmed;Confirmed;Confirmed;Confirmed;Confirmed                           1
    17 Confirmed;Confirmed;Confirmed;Suspected;Confirmed;Suspected                 1
    18 Confirmed;Confirmed;Suspected;Suspected                                     1
    19 Confirmed;Confirmed;Suspected;Suspected;Suspected;Suspected                 1
    20 Confirmed;Suspected;Confirmed                                               1
    21 Confirmed;Suspected;Confirmed;Suspected;Suspected                           1
    22 Suspected;Confirmed;Confirmed;Confirmed                                     1
    23 Suspected;Confirmed;Confirmed;Suspected;Suspected                           1
    24 Suspected;Suspected;Confirmed                                               1
    25 Suspected;Suspected;Confirmed;Confirmed;Suspected;Suspected                 1
    26 Suspected;Suspected;Confirmed;Suspected;Confirmed;Confirmed;Suspected;…     1
    27 Suspected;Suspected;Suspected;Suspected;Confirmed;Confirmed;Confirmed;…     1

Code

\
`# check whether reports with missing status list a cause`\
`foodborne_single`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``etiology_status``)``)`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``etiology``, sort ``=`` ``TRUE``)`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``20``)`

    # A tibble: 1 × 2
      etiology     n
      <chr>    <int>
    1 <NA>       975

Excluding `Multiple` and `N/A` left 5,766 outbreaks across 24
categories, or 23.3% of the 24,729 reported foodborne outbreaks. All 975
outbreaks (16.9%) with a missing etiology status also had a missing
etiology. From these data alone, I could not determine whether
investigators were unable to identify a cause or whether that
information was omitted from the report.

### Defining the Analytical Sample

I coded `confirmed` as 1 if *at least one* of the listed causes was
confirmed. For instance, an outbreak with one suspected and one
confirmed cause counted as a single confirmed outbreak. I coded reports
with only suspected causes or a missing status as 0. Thus, the outcome
measures whether the report documents a confirmed cause. I revisited the
decision to include missing statuses in the sensitivity analysis.

Code

\
`# binary outcome variable`\
`foodborne_final`` ``<-`` ``foodborne_single`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    confirmed ``=`` `[`case_when`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html)`(`\
`      `[`is.na`](https://rdrr.io/r/base/NA.html)`(``etiology_status``)`` ``~`` ``0``,`\
`      `[`str_detect`](https://stringr.tidyverse.org/reference/str_detect.html)`(``etiology_status``, ``"Confirmed"``)`` ``~`` ``1``,`\
`      ``TRUE`` ``~`` ``0`\
`    ``)`\
`  ``)`\
\
`# dist of outcome variable`\
`foodborne_final`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``confirmed``)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(``proportion ``=`` ``n`` ``/`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``n``)``)`

    # A tibble: 2 × 3
      confirmed     n proportion
          <dbl> <int>      <dbl>
    1         0  2156      0.374
    2         1  3610      0.626

### Descriptive Statistics

Of the 5,766 outbreaks, 3,610 (62.6%) had at least one confirmed cause.
Of the remaining 2,156 outbreaks, 1,181 listed only suspected causes and
975 had no recorded status.

Code

\
`# summary statistics by food category`\
`category_summary`` ``<-`` ``foodborne_final`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``ifsac_category``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    outbreaks ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    confirmed_n ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``confirmed``)``,`\
`    proportion ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``confirmed``)``,`\
`    missing ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``etiology_status``)``)``,`\
`    .groups ``=`` ``"drop"`\
`  ``)`` ``|>`\
`  `[`arrange`](https://dplyr.tidyverse.org/reference/arrange.html)`(`[`desc`](https://dplyr.tidyverse.org/reference/desc.html)`(``proportion``)``)`\
\
`category_summary`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``)`

    # A tibble: 24 × 5
       ifsac_category        outbreaks confirmed_n proportion missing
       <chr>                     <int>       <dbl>      <dbl>   <int>
     1 Sprouts                      57          53      0.930       3
     2 Game                         38          35      0.921       0
     3 Other Aquatic Animals        14          12      0.857       1
     4 Nuts-seeds                   33          28      0.848       3
     5 Other Meat                   19          16      0.842       2
     6 Herbs                        81          68      0.840       4
     7 Eggs                        204         171      0.838      18
     8 Dairy                       398         313      0.786      24
     9 Fish                       1067         835      0.783      79
    10 Fruits                      287         210      0.732      33
    11 Fungi                        48          34      0.708       5
    12 Vegetable Row Crops         284         201      0.708      31
    13 Seeded Vegetables           157         100      0.637      25
    14 Other Poultry                13           8      0.615       1
    15 Pork                        370         221      0.597      71
    16 Turkey                      217         120      0.553      48
    17 Chicken                     620         339      0.547     152
    18 Oils-sugars                  13           7      0.538       5
    19 Mollusks                    481         246      0.511      64
    20 Other                       194          98      0.505      39
    21 Beef                        750         362      0.483     230
    22 Root/Underground             90          35      0.389      23
    23 Crustaceans                 117          43      0.368      53
    24 Grains-beans                214          55      0.257      61

Given the considerable variation in sample sizes across food categories,
I calculated exact 95% binomial confidence intervals for the proportion
of outbreaks with a confirmed etiology within each food category using
the [`binom.test()`](https://rdrr.io/r/stats/binom.test.html) function.

Code

\
`# exact 95% binomial confidence intervals for each category`\
`category_ci`` ``<-`` ``category_summary`` ``|>`\
`  `[`rowwise`](https://dplyr.tidyverse.org/reference/rowwise.html)`(``)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    ci ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(`[`binom.test`](https://rdrr.io/r/stats/binom.test.html)`(``confirmed_n``, ``outbreaks``)``$``conf.int``)``,`\
`    lower ``=`` ``ci``[``1``]``,`\
`    upper ``=`` ``ci``[``2``]``,`\
`    label ``=`` `[`paste0`](https://rdrr.io/r/base/paste.html)`(``ifsac_category``, ``" (n = "``, ``outbreaks``, ``")"``)`\
`  ``)`` ``|>`\
`  `[`ungroup`](https://dplyr.tidyverse.org/reference/group_by.html)`(``)`

Code

\
`overall`` ``<-`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``foodborne_final``$``confirmed``)`\
\
`category_ci`` ``|>`\
`  `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``proportion``,`\
`             y ``=`` `[`reorder`](https://rdrr.io/r/stats/reorder.factor.html)`(``label``, ``proportion``)``)``)`` ``+`\
`  `[`geom_vline`](https://ggplot2.tidyverse.org/reference/geom_abline.html)`(`\
`    xintercept ``=`` ``overall``,`\
`    linetype ``=`` ``"dashed"``,`\
`    color ``=`` ``"red"`\
`  ``)`` ``+`\
`  `[`geom_errorbar`](https://ggplot2.tidyverse.org/reference/geom_linerange.html)`(`\
`    `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``xmin ``=`` ``lower``, xmax ``=`` ``upper``)``,`\
`    orientation ``=`` ``"y"``,`\
`    width ``=`` ``0.2``,`\
`    color ``=`` ``"steelblue"`\
`  ``)`` ``+`\
`  `[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(``size ``=`` ``2.5``, color ``=`` ``"steelblue4"``)`` ``+`\
`  `[`scale_x_continuous`](https://ggplot2.tidyverse.org/reference/scale_continuous.html)`(`\
`    labels ``=`` ``scales``::`[`label_percent`](https://scales.r-lib.org/reference/label_percent.html)`(``)``,`\
`    limits ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``1``)`\
`  ``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(`\
`    title ``=`` ``"Etiology Confirmation by Food Category"``,`\
`    subtitle ``=`` `[`paste`](https://rdrr.io/r/base/paste.html)`(``"Dashed line shows the overall proportion of"``,`\
`                     ``scales``::`[`percent`](https://scales.r-lib.org/reference/percent_format.html)`(``overall``, accuracy ``=`` ``0.1``)``)``,`\
`    x ``=`` ``"Percentage of outbreaks with a documented confirmed etiology"``,`\
`    y ``=`` ``NULL`\
`  ``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`

![Documented confirmation ranged from 25.7% for grains-beans to 93.0%
for sprouts. Categories with fewer outbreaks generally had wider
intervals.](waterborne_files/figure-html/unnamed-chunk-10-1.png)

Proportion of outbreaks with a documented confirmed etiology by IFSAC
food category, with 95% binomial confidence intervals.

From the figure above, we see that there is considerable variability in
the proportion of outbreaks with a confirmed etiology across food
categories. Sprouts and game have the highest observed proportions of
confirmed etiologies (93.0% and 92.1%, respectively), whereas
grains-beans and crustaceans have the lowest (25.7% and 36.8%,
respectively).

However, there is also considerable variation in the *number* of
reported outbreaks across food categories. For instance, there are 1,067
reported outbreaks associated with fish, compared to only 57 associated
with sprouts. As a result, some of these estimates are subject to
considerably more uncertainty than others.

### Missing Etiology Status by Food Category

Code

\
`# proportion with missing etiology status by food category`\
`missing_summary`` ``<-`` ``category_summary`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    prop_missing ``=`` ``missing`` ``/`` ``outbreaks`\
`  ``)`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``ifsac_category``, ``outbreaks``, ``missing``,`\
`         ``prop_missing``, ``proportion``)`` ``|>`\
`  `[`arrange`](https://dplyr.tidyverse.org/reference/arrange.html)`(`[`desc`](https://dplyr.tidyverse.org/reference/desc.html)`(``prop_missing``)``)`\
\
`missing_summary`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``)`

    # A tibble: 24 × 5
       ifsac_category        outbreaks missing prop_missing proportion
       <chr>                     <int>   <int>        <dbl>      <dbl>
     1 Crustaceans                 117      53       0.453       0.368
     2 Oils-sugars                  13       5       0.385       0.538
     3 Beef                        750     230       0.307       0.483
     4 Grains-beans                214      61       0.285       0.257
     5 Root/Underground             90      23       0.256       0.389
     6 Chicken                     620     152       0.245       0.547
     7 Turkey                      217      48       0.221       0.553
     8 Other                       194      39       0.201       0.505
     9 Pork                        370      71       0.192       0.597
    10 Seeded Vegetables           157      25       0.159       0.637
    11 Mollusks                    481      64       0.133       0.511
    12 Fruits                      287      33       0.115       0.732
    13 Vegetable Row Crops         284      31       0.109       0.708
    14 Other Meat                   19       2       0.105       0.842
    15 Fungi                        48       5       0.104       0.708
    16 Nuts-seeds                   33       3       0.0909      0.848
    17 Eggs                        204      18       0.0882      0.838
    18 Other Poultry                13       1       0.0769      0.615
    19 Fish                       1067      79       0.0740      0.783
    20 Other Aquatic Animals        14       1       0.0714      0.857
    21 Dairy                       398      24       0.0603      0.786
    22 Sprouts                      57       3       0.0526      0.930
    23 Herbs                        81       4       0.0494      0.840
    24 Game                         38       0       0           0.921

From the above output, we see there is considerable variability in the
proportion of missing etiology statuses across food categories, ranging
from 0% for game to 45.3% for crustaceans. Additionally, some of the
food categories with the lowest observed proportions of confirmed
etiologies have relatively large proportions of missing etiology
statuses.

Since I coded missing statuses as 0, categories with more missing
information have fewer opportunities to record a confirmation. For
example, only 64 of the 117 crustacean outbreaks had a recorded status.
The same 43 confirmed outbreaks represent 36.8% of all 117 reports but
67.2% of those 64 reports. This difference motivated my first
sensitivity analysis.

### Distribution of Potential Covariates

Code

\
`# distribution of year and outbreak size`\
`foodborne_final`` ``|>`\
`  `[`select`](https://dplyr.tidyverse.org/reference/select.html)`(``year``, ``illnesses``)`` ``|>`\
`  `[`summary`](https://rdrr.io/r/base/summary.html)`(``)`

          year        illnesses
     Min.   :1998   Min.   :   2.0
     1st Qu.:2002   1st Qu.:   3.0
     Median :2007   Median :   6.0
     Mean   :2009   Mean   :  20.7
     3rd Qu.:2015   3rd Qu.:  18.0
     Max.   :2023   Max.   :1939.0  

Code

\
`# dist of outbreak sizes by food category`\
`foodborne_final`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``ifsac_category``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    mean_size ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``illnesses``)``,`\
`    median_size ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``illnesses``)``,`\
`    sd_size ``=`` `[`sd`](https://rdrr.io/r/stats/sd.html)`(``illnesses``)``,`\
`    max_size ``=`` `[`max`](https://rdrr.io/r/base/Extremes.html)`(``illnesses``)``,`\
`    median_year ``=`` `[`median`](https://rdrr.io/r/stats/median.html)`(``year``)``,`\
`    .groups ``=`` ``"drop"`\
`  ``)`` ``|>`\
`  `[`arrange`](https://dplyr.tidyverse.org/reference/arrange.html)`(`[`desc`](https://dplyr.tidyverse.org/reference/desc.html)`(``median_size``)``)`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``)`

    # A tibble: 24 × 6
       ifsac_category        mean_size median_size sd_size max_size median_year
       <chr>                     <dbl>       <dbl>   <dbl>    <int>       <dbl>
     1 Sprouts                   33.5         20     45.1       256       2009
     2 Nuts-seeds                65.1         18    169.        715       2012
     3 Fruits                    38.3         16     74.3       736       2009
     4 Seeded Vegetables         66.2         16    178.       1500       2007
     5 Turkey                    35.0         16     62.8       557       2006
     6 Vegetable Row Crops       31.1         16     66.2       935       2012.
     7 Other                     25.1         12.5   33.5       199       2005
     8 Pork                      23.4         12.5   34.9       333       2007
     9 Eggs                      30.7          9    139.       1939       2004
    10 Herbs                     41.7          9     94.6       592       2018
    11 Other Meat                12.5          9     12.7        50       2013
    12 Root/Underground          43.7          8    161.       1132       2006
    13 Chicken                   20.0          7     52.8       741       2007
    14 Dairy                     19.4          7     86.0      1644       2011
    15 Oils-sugars               14.8          7     16.5        50       2007
    16 Beef                      18.3          6     33.0       436       2004
    17 Grains-beans              14.5          6     25.6       179       2008
    18 Crustaceans               10.5          5     18.0       118       2004
    19 Game                       7.16         4      7.88       33       2011
    20 Mollusks                  11.0          4     33.4       400       2013
    21 Fish                       5.30         3     18.5       425       2006
    22 Fungi                      7.19         3     11.4        55       2011
    23 Other Aquatic Animals      3.64         3      1.69        8       2016.
    24 Other Poultry              8.15         3     15.1        57       2013 

Code

\
`# dist of outbreaks across states`\
`foodborne_final`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``state``, sort ``=`` ``TRUE``)`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``)`

    # A tibble: 53 × 2
       state                    n
       <chr>                <int>
     1 Florida                912
     2 California             586
     3 Multistate             490
     4 New York               335
     5 Washington             299
     6 Hawaii                 292
     7 Minnesota              248
     8 Ohio                   226
     9 Michigan               163
    10 Colorado               155
    11 Maryland               153
    12 Illinois               146
    13 Wisconsin              145
    14 Pennsylvania           144
    15 Georgia                111
    16 Oregon                 108
    17 Massachusetts           85
    18 Puerto Rico             82
    19 Tennessee               76
    20 Virginia                73
    21 Texas                   67
    22 Alaska                  62
    23 South Carolina          62
    24 Utah                    57
    25 Connecticut             56
    26 Alabama                 49
    27 Iowa                    44
    28 North Carolina          43
    29 Idaho                   42
    30 Kansas                  40
    31 New Jersey              36
    32 Missouri                33
    33 Rhode Island            31
    34 Arizona                 30
    35 Maine                   27
    36 Indiana                 25
    37 Louisiana               23
    38 Nebraska                19
    39 Nevada                  18
    40 New Hampshire           18
    41 Vermont                 18
    42 Wyoming                 16
    43 Arkansas                15
    44 Guam                    14
    45 Kentucky                14
    46 North Dakota            13
    47 Montana                 12
    48 Oklahoma                12
    49 New Mexico              10
    50 West Virginia            9
    51 District of Columbia     8
    52 Mississippi              7
    53 South Dakota             7

The distribution of outbreak sizes is considerably right-skewed, with a
mean of 20.7 illnesses and a median of only 6 illnesses per outbreak.
Additionally, the median outbreak size varies across food categories.
Given that larger outbreaks may receive more extensive investigations,
it may be important to account for outbreak size in analysis.

The reported foodborne outbreaks included in this analysis span from
1998 to 2023. Over such a span of time, changes in investigation and
reporting practices are not unreasonable. As a result, accounting for
calendar year seems to be a reasonable course of action.

Code

\
`# confirmation and missingness over time`\
`year_summary`` ``<-`` ``foodborne_final`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``year``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    confirmed ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``confirmed``)``,`\
`    missing ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``etiology_status``)``)``,`\
`    .groups ``=`` ``"drop"`\
`  ``)`` ``|>`\
`  `[`pivot_longer`](https://tidyr.tidyverse.org/reference/pivot_longer.html)`(`\
`    cols ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``confirmed``, ``missing``)``,`\
`    names_to ``=`` ``"status"``,`\
`    values_to ``=`` ``"proportion"`\
`  ``)`\
\
`year_summary`` ``|>`\
`  `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``year``, y ``=`` ``proportion``, color ``=`` ``status``)``)`` ``+`\
`  `[`geom_line`](https://ggplot2.tidyverse.org/reference/geom_path.html)`(``linewidth ``=`` ``1``)`` ``+`\
`  `[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(``size ``=`` ``2``)`` ``+`\
`  `[`scale_y_continuous`](https://ggplot2.tidyverse.org/reference/scale_continuous.html)`(`\
`    labels ``=`` ``scales``::`[`label_percent`](https://scales.r-lib.org/reference/label_percent.html)`(``)``,`\
`    limits ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``1``)`\
`  ``)`` ``+`\
`  `[`scale_color_manual`](https://ggplot2.tidyverse.org/reference/scale_manual.html)`(`\
`    values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"confirmed"`` ``=`` ``"steelblue"``,`\
`               ``"missing"`` ``=`` ``"red"``)``,`\
`    labels ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Confirmed"``, ``"Missing"``)`\
`  ``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(`\
`    title ``=`` ``"Etiology Confirmation and Missingness Over Time"``,`\
`    x ``=`` ``"Year"``,`\
`    y ``=`` ``"Proportion of Outbreaks"``,`\
`    color ``=`` ``"Etiology Status"`\
`  ``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`` ``+`\
`  `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(``legend.position ``=`` ``"bottom"``)`

![Documented confirmation rose from 42.4% to 80.4% between 1998 and
2023. Missing status declined from 41.0% to
4.3%.](waterborne_files/figure-html/unnamed-chunk-15-1.png)

Each percentage uses all outbreaks in the analytical sample for that
year as its denominator. The remaining outbreaks had only suspected
causes.

From the figure above, we see the proportion of outbreaks with a
documented confirmed etiology increased from 42.4% in 1998 to 80.4% in
2023. Over this same period, the proportion of outbreaks with a
*missing* etiology status decreased from 41.0% to 4.3%. Given that
outbreaks with a missing status have been classified as having no
documented confirmation, it is possible that some of the increase we see
may reflect changes in reporting practices.

### Geographic Region

Given the considerable variation in the number of reported outbreaks
across states, I grouped the states into the four [U.S. Census Bureau
regions](https://www.census.gov/programs-surveys/geography/about/glossary.html).
I included the District of Columbia in the South and retained Puerto
Rico, Guam, and multistate outbreaks as separate categories.

Code

\
`# regions and outbreaks outside the regions`\
`foodborne_final`` ``<-`` ``foodborne_final`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    region ``=`` `[`case_when`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html)`(`\
`      ``state`` ``==`` ``"District of Columbia"`` ``~`` ``"South"``,`\
`      ``state`` `[`%in%`](https://rdrr.io/r/base/match.html)` `[`c`](https://rdrr.io/r/base/c.html)`(``"Puerto Rico"``, ``"Guam"``, ``"Multistate"``)`` ``~`` ``state``,`\
`      ``TRUE`` ``~`` `[`as.character`](https://rdrr.io/r/base/character.html)`(``state.region``[`[`match`](https://rdrr.io/r/base/match.html)`(``state``, ``state.name``)``]``)`\
`    ``)``,`\
`    region ``=`` `[`if_else`](https://dplyr.tidyverse.org/reference/if_else.html)`(``region`` ``==`` ``"North Central"``, ``"Midwest"``, ``region``)`\
`  ``)`\
\
[`stopifnot`](https://rdrr.io/r/base/stopifnot.html)`(``!`[`anyNA`](https://rdrr.io/r/base/NA.html)`(``foodborne_final``$``region``)``)`\
\
`foodborne_final`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``region``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    outbreaks ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    prop_confirmed ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``confirmed``)``,`\
`    prop_missing ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``etiology_status``)``)``,`\
`    .groups ``=`` ``"drop"`\
`  ``)`

    # A tibble: 7 × 4
      region      outbreaks prop_confirmed prop_missing
      <chr>           <int>          <dbl>        <dbl>
    1 Guam               14          0.214        0.357
    2 Midwest          1109          0.654        0.183
    3 Multistate        490          0.990        0
    4 Northeast         750          0.741        0.121
    5 Puerto Rico        82          0.671        0.134
    6 South            1634          0.462        0.293
    7 West             1687          0.611        0.111

Among the four Census regions, the proportion of outbreaks with a
documented confirmed etiology ranged from 46.2% in the South to 74.1% in
the Northeast. Additionally, 99.0% of the 490 multistate outbreaks had a
documented confirmed etiology.

## Statistical Analysis

Given the binary outcome, I used logistic regression to investigate the
association between food category and the odds of documented
confirmation. I chose fish as the reference category, as it had the
largest number of outbreaks (1,067). I first fit an unadjusted model and
then added calendar year, outbreak size, and geographic region in
succession.

I treated calendar year as a categorical variable to allow the odds of
confirmation to vary freely from year to year. I used the base 2
logarithm of outbreak size so that a one-unit increase corresponds to a
doubling of the number of illnesses. In the fully adjusted model, each
food category is compared with fish for outbreaks in the same year and
geographic group with the same number of illnesses.

### Logistic Regression Models

Code

\
`# set the reference categories`\
`model_data`` ``<-`` ``foodborne_final`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    ifsac_category ``=`` `[`relevel`](https://rdrr.io/r/stats/relevel.html)`(`[`factor`](https://rdrr.io/r/base/factor.html)`(``ifsac_category``)``, ref ``=`` ``"Fish"``)``,`\
`    region ``=`` `[`relevel`](https://rdrr.io/r/stats/relevel.html)`(`[`factor`](https://rdrr.io/r/base/factor.html)`(``region``)``, ref ``=`` ``"Midwest"``)``,`\
`    year ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(``year``)`\
`  ``)`\
\
`# intercept-only model`\
`m0`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``1``,`\
`          family ``=`` ``binomial``, data ``=`` ``model_data``)`\
\
`# unadjusted model`\
`m1`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``ifsac_category``,`\
`          family ``=`` ``binomial``, data ``=`` ``model_data``)`\
\
`# adjusting for calendar year`\
`m2`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``ifsac_category`` ``+`` ``year``,`\
`          family ``=`` ``binomial``, data ``=`` ``model_data``)`\
\
`# additionally adjusting for outbreak size`\
`m3`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``ifsac_category`` ``+`` ``year`` ``+`\
`            `[`log2`](https://rdrr.io/r/base/Log.html)`(``illnesses``)``,`\
`          family ``=`` ``binomial``, data ``=`` ``model_data``)`\
\
`# additionally adjusting for geographic region`\
`m4`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``ifsac_category`` ``+`` ``year`` ``+`\
`            `[`log2`](https://rdrr.io/r/base/Log.html)`(``illnesses``)`` ``+`` ``region``,`\
`          family ``=`` ``binomial``, data ``=`` ``model_data``)`

Code

\
`# likelihood ratio tests`\
[`anova`](https://rdrr.io/r/stats/anova.html)`(``m0``, ``m1``, ``m2``, ``m3``, ``m4``, test ``=`` ``"LRT"``)`

    Analysis of Deviance Table

    Model 1: confirmed ~ 1
    Model 2: confirmed ~ ifsac_category
    Model 3: confirmed ~ ifsac_category + year
    Model 4: confirmed ~ ifsac_category + year + log2(illnesses)
    Model 5: confirmed ~ ifsac_category + year + log2(illnesses) + region
      Resid. Df Resid. Dev Df Deviance  Pr(>Chi)
    1      5765     7622.7
    2      5742     7007.9 23   614.85 < 2.2e-16 ***
    3      5717     6630.3 25   377.57 < 2.2e-16 ***
    4      5716     6272.2  1   358.06 < 2.2e-16 ***
    5      5710     5923.9  6   348.34 < 2.2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Each addition to the model reduced residual deviance ($`p < 0.001`$ for
each likelihood ratio test). The first comparison tests the association
with food category alone. To address my primary question, I also
compared two models that both include year, outbreak size, and
geographic region. Only the full model includes food category.

Code

\
`# model excluding food category`\
`m_reduced`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``year`` ``+`` `[`log2`](https://rdrr.io/r/base/Log.html)`(``illnesses``)`` ``+`` ``region``,`\
`                 family ``=`` ``binomial``, data ``=`` ``model_data``)`\
\
`# test for overall association with food category`\
[`anova`](https://rdrr.io/r/stats/anova.html)`(``m_reduced``, ``m4``, test ``=`` ``"LRT"``)`

    Analysis of Deviance Table

    Model 1: confirmed ~ year + log2(illnesses) + region
    Model 2: confirmed ~ ifsac_category + year + log2(illnesses) + region
      Resid. Df Resid. Dev Df Deviance  Pr(>Chi)
    1      5733     6643.2
    2      5710     5923.9 23   719.34 < 2.2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

## Results

The likelihood ratio test provided strong evidence that the odds of
documented confirmation differed across food categories after adjustment
($`G^2 = 719.34`$, 23 degrees of freedom, $`p < 0.001`$). This test
considers all 23 food category coefficients together. I then examined
the individual comparisons with fish.

### Unadjusted and Adjusted Odds Ratios

An odds ratio (OR) below 1 indicates lower odds of documented
confirmation than for fish. I exponentiated the estimated logistic
regression coefficients and their 95% Wald confidence limits to obtain
ORs and their confidence intervals (CIs).

Code

\
`# unadjusted ORs and 95% CIs`\
`or_unadj`` ``<-`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  OR ``=`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``m1``)``,`\
`  `[`confint.default`](https://rdrr.io/r/stats/confint.html)`(``m1``)`\
`)``)`\
\
`# adjusted ORs and 95% CIs`\
`or_adj`` ``<-`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(`\
`  OR ``=`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``m4``)``,`\
`  `[`confint.default`](https://rdrr.io/r/stats/confint.html)`(``m4``)`\
`)``)`\
\
`# just food category coefficients`\
`or_unadj`` ``<-`` ``or_unadj``[`[`grep`](https://rdrr.io/r/base/grep.html)`(``"ifsac_category"``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_unadj``)``)``, ``]`\
`or_adj`` ``<-`` ``or_adj``[`[`grep`](https://rdrr.io/r/base/grep.html)`(``"ifsac_category"``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_adj``)``)``, ``]`\
\
[`round`](https://rdrr.io/r/base/Round.html)`(``or_unadj``, ``3``)`

                                           OR 2.5 % 97.5 %
    ifsac_categoryBeef                  0.259 0.211  0.318
    ifsac_categoryChicken               0.335 0.270  0.416
    ifsac_categoryCrustaceans           0.161 0.108  0.242
    ifsac_categoryDairy                 1.023 0.773  1.354
    ifsac_categoryEggs                  1.440 0.965  2.148
    ifsac_categoryFruits                0.758 0.562  1.022
    ifsac_categoryFungi                 0.675 0.356  1.279
    ifsac_categoryGame                  3.242 0.989 10.626
    ifsac_categoryGrains-beans          0.096 0.068  0.135
    ifsac_categoryHerbs                 1.453 0.789  2.677
    ifsac_categoryMollusks              0.291 0.231  0.366
    ifsac_categoryNuts-seeds            1.556 0.594  4.074
    ifsac_categoryOils-sugars           0.324 0.108  0.974
    ifsac_categoryOther                 0.284 0.207  0.389
    ifsac_categoryOther Aquatic Animals 1.667 0.370  7.501
    ifsac_categoryOther Meat            1.482 0.428  5.129
    ifsac_categoryOther Poultry         0.445 0.144  1.372
    ifsac_categoryPork                  0.412 0.320  0.531
    ifsac_categoryRoot/Underground      0.177 0.113  0.277
    ifsac_categorySeeded Vegetables     0.487 0.341  0.696
    ifsac_categorySprouts               3.681 1.320 10.264
    ifsac_categoryTurkey                0.344 0.253  0.466
    ifsac_categoryVegetable Row Crops   0.673 0.501  0.903

Code

\
[`round`](https://rdrr.io/r/base/Round.html)`(``or_adj``, ``3``)`

                                           OR 2.5 % 97.5 %
    ifsac_categoryBeef                  0.137 0.108  0.174
    ifsac_categoryChicken               0.173 0.136  0.221
    ifsac_categoryCrustaceans           0.125 0.080  0.197
    ifsac_categoryDairy                 0.421 0.309  0.572
    ifsac_categoryEggs                  0.896 0.586  1.372
    ifsac_categoryFruits                0.219 0.154  0.311
    ifsac_categoryFungi                 0.329 0.165  0.655
    ifsac_categoryGame                  2.017 0.598  6.797
    ifsac_categoryGrains-beans          0.041 0.028  0.060
    ifsac_categoryHerbs                 0.576 0.295  1.127
    ifsac_categoryMollusks              0.154 0.119  0.200
    ifsac_categoryNuts-seeds            0.113 0.029  0.441
    ifsac_categoryOils-sugars           0.136 0.041  0.449
    ifsac_categoryOther                 0.131 0.091  0.188
    ifsac_categoryOther Aquatic Animals 0.980 0.214  4.486
    ifsac_categoryOther Meat            0.746 0.207  2.696
    ifsac_categoryOther Poultry         0.193 0.059  0.626
    ifsac_categoryPork                  0.179 0.134  0.240
    ifsac_categoryRoot/Underground      0.072 0.042  0.123
    ifsac_categorySeeded Vegetables     0.128 0.084  0.197
    ifsac_categorySprouts               0.923 0.295  2.881
    ifsac_categoryTurkey                0.126 0.089  0.179
    ifsac_categoryVegetable Row Crops   0.156 0.110  0.221

Code

\
`# unadjusted estimates`\
`unadj_df`` ``<-`` `[`tibble`](https://tibble.tidyverse.org/reference/tibble.html)`(`\
`  category ``=`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"ifsac_category"``, ``""``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_unadj``)``)``,`\
`  OR ``=`` ``or_unadj``[``, ``1``]``,`\
`  lower ``=`` ``or_unadj``[``, ``2``]``,`\
`  upper ``=`` ``or_unadj``[``, ``3``]``,`\
`  model ``=`` ``"Unadjusted"`\
`)`\
\
`# adjusted estimates`\
`adj_df`` ``<-`` `[`tibble`](https://tibble.tidyverse.org/reference/tibble.html)`(`\
`  category ``=`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"ifsac_category"``, ``""``, `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_adj``)``)``,`\
`  OR ``=`` ``or_adj``[``, ``1``]``,`\
`  lower ``=`` ``or_adj``[``, ``2``]``,`\
`  upper ``=`` ``or_adj``[``, ``3``]``,`\
`  model ``=`` ``"Adjusted"`\
`)`\
\
`# combine`\
`forest_data`` ``<-`` `[`bind_rows`](https://dplyr.tidyverse.org/reference/bind_rows.html)`(``unadj_df``, ``adj_df``)`\
\
`# order food categories by adjusted OR`\
`forest_data`` ``<-`` ``forest_data`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    category ``=`` `[`factor`](https://rdrr.io/r/base/factor.html)`(`\
`      ``category``,`\
`      levels ``=`` ``adj_df``$``category``[`[`order`](https://rdrr.io/r/base/order.html)`(``adj_df``$``OR``)``]`\
`    ``)`\
`  ``)`

Code

\
`pd`` ``<-`` `[`position_dodge`](https://ggplot2.tidyverse.org/reference/position_dodge.html)`(``width ``=`` ``0.5``)`\
\
`forest_data`` ``|>`\
`  `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``OR``, y ``=`` ``category``, color ``=`` ``model``)``)`` ``+`\
`  `[`geom_vline`](https://ggplot2.tidyverse.org/reference/geom_abline.html)`(`\
`    xintercept ``=`` ``1``,`\
`    linetype ``=`` ``"dashed"``,`\
`    color ``=`` ``"black"`\
`  ``)`` ``+`\
`  `[`geom_errorbar`](https://ggplot2.tidyverse.org/reference/geom_linerange.html)`(`\
`    `[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``xmin ``=`` ``lower``, xmax ``=`` ``upper``)``,`\
`    orientation ``=`` ``"y"``,`\
`    position ``=`` ``pd``,`\
`    width ``=`` ``0.2`\
`  ``)`` ``+`\
`  `[`geom_point`](https://ggplot2.tidyverse.org/reference/geom_point.html)`(`\
`    position ``=`` ``pd``,`\
`    size ``=`` ``2`\
`  ``)`` ``+`\
`  `[`scale_x_log10`](https://ggplot2.tidyverse.org/reference/scale_continuous.html)`(`\
`    breaks ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0.025``, ``0.05``, ``0.1``, ``0.25``, ``0.5``, ``1``, ``2``, ``5``, ``10``)`\
`  ``)`` ``+`\
`  `[`scale_color_manual`](https://ggplot2.tidyverse.org/reference/scale_manual.html)`(`\
`    values ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Unadjusted"`` ``=`` ``"grey"``,`\
`               ``"Adjusted"`` ``=`` ``"steelblue"``)`\
`  ``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(`\
`    title ``=`` ``"Odds Ratios for Documented Etiology Confirmation"``,`\
`    subtitle ``=`` ``"Reference category: Fish"``,`\
`    x ``=`` ``"Odds Ratio (log scale)"``,`\
`    y ``=`` ``NULL``,`\
`    color ``=`` ``NULL`\
`  ``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`` ``+`\
`  `[`theme`](https://ggplot2.tidyverse.org/reference/theme.html)`(`\
`    legend.position ``=`` ``"bottom"``,`\
`    panel.grid.minor ``=`` `[`element_blank`](https://ggplot2.tidyverse.org/reference/element.html)`(``)`\
`  ``)`

![Forest plot of 23 comparisons with fish. Grains-beans had the lowest
adjusted odds ratio. The estimate for sprouts moved close to one after
adjustment.](waterborne_files/figure-html/unnamed-chunk-22-1.png)

Unadjusted and adjusted ORs with 95% Wald CIs for documented etiology
confirmation (fish as the reference category).

From the figure above, we see that adjustment for calendar year,
outbreak size, and geographic region resulted in a decrease in the
estimated OR for each of the 23 food categories relative to fish. Of
these 23 categories, 17 had adjusted 95% confidence intervals that fell
entirely below 1.

In particular, outbreaks associated with grains-beans had the lowest
estimated adjusted odds of having a documented confirmed etiology. After
accounting for calendar year, outbreak size, and geographic region,
outbreaks associated with grains-beans had approximately 95.9% lower
odds of having a documented confirmed etiology compared to outbreaks
associated with fish (OR 0.041, 95% CI 0.028–0.060).

### Changes Following Adjustment

Sprouts had the highest observed proportion of outbreaks with a
confirmed cause (53 of 57). The unadjusted OR relative to fish was 3.681
(95% CI 1.320–10.264), whereas the adjusted OR was 0.923 (95% CI
0.295–2.881). Similarly, the estimated OR for nuts-seeds decreased from
1.556 to 0.113. I compared the estimates across successive models to see
when these changes occurred.

Code

\
`# ORs across successive models`\
`or_comparison`` ``<-`` `[`tibble`](https://tibble.tidyverse.org/reference/tibble.html)`(`\
`  category ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_unadj``)``,`\
`  unadjusted ``=`` ``or_unadj``[``, ``1``]``,`\
`  year ``=`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`coef`](https://rdrr.io/r/stats/coef.html)`(``m2``)``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_unadj``)``]``)``,`\
`  year_size ``=`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`coef`](https://rdrr.io/r/stats/coef.html)`(``m3``)``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_unadj``)``]``)``,`\
`  fully_adjusted ``=`` ``or_adj``[``, ``1``]`\
`)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    category ``=`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"ifsac_category"``, ``""``, ``category``)``,`\
`    `[`across`](https://dplyr.tidyverse.org/reference/across.html)`(`[`where`](https://tidyselect.r-lib.org/reference/where.html)`(``is.numeric``)``, ``~`` `[`round`](https://rdrr.io/r/base/Round.html)`(``.x``, ``3``)``)`\
`  ``)`\
\
`or_comparison`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``, width ``=`` ``Inf``)`

    # A tibble: 23 × 5
       category              unadjusted  year year_size fully_adjusted
       <chr>                      <dbl> <dbl>     <dbl>          <dbl>
     1 Beef                       0.259 0.282     0.164          0.137
     2 Chicken                    0.335 0.304     0.182          0.173
     3 Crustaceans                0.161 0.164     0.115          0.125
     4 Dairy                      1.02  0.781     0.504          0.421
     5 Eggs                       1.44  1.76      1.00           0.896
     6 Fruits                     0.758 0.677     0.283          0.219
     7 Fungi                      0.675 0.496     0.448          0.329
     8 Game                       3.24  2.82      2.37           2.02
     9 Grains-beans               0.096 0.074     0.042          0.041
    10 Herbs                      1.45  1.14      0.589          0.576
    11 Mollusks                   0.291 0.215     0.169          0.154
    12 Nuts-seeds                 1.56  1.12      0.503          0.113
    13 Oils-sugars                0.324 0.31      0.178          0.136
    14 Other                      0.284 0.279     0.13           0.131
    15 Other Aquatic Animals      1.67  1.10      1.03           0.98
    16 Other Meat                 1.48  1.25      0.754          0.746
    17 Other Poultry              0.445 0.274     0.243          0.193
    18 Pork                       0.412 0.368     0.174          0.179
    19 Root/Underground           0.177 0.164     0.08           0.072
    20 Seeded Vegetables          0.487 0.434     0.168          0.128
    21 Sprouts                    3.68  3.57      1.60           0.923
    22 Turkey                     0.344 0.323     0.133          0.126
    23 Vegetable Row Crops        0.673 0.535     0.222          0.156

Adding outbreak size decreased the estimated OR for every food category
relative to fish. For sprouts, the OR fell from 3.57 to 1.60 at this
step. The median outbreak involved 20 illnesses for sprouts and only 3
for fish.

Adding geographic region further reduced the OR for sprouts to 0.92 and
the OR for nuts-seeds from 0.50 to 0.11. Since 485 of the 490 multistate
outbreaks had a documented confirmed cause, I was interested in how
often these food categories were involved in multistate outbreaks.

Code

\
`# dist of multistate outbreaks across food categories`\
`model_data`` ``|>`\
`  `[`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)`(``ifsac_category``)`` ``|>`\
`  `[`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)`(`\
`    outbreaks ``=`` `[`n`](https://dplyr.tidyverse.org/reference/context.html)`(``)``,`\
`    multistate ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(``state`` ``==`` ``"Multistate"``)``,`\
`    prop_multistate ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``state`` ``==`` ``"Multistate"``)``,`\
`    confirmed_multistate ``=`` `[`sum`](https://rdrr.io/r/base/sum.html)`(`\
`      ``state`` ``==`` ``"Multistate"`` ``&`` ``confirmed`` ``==`` ``1`\
`    ``)``,`\
`    .groups ``=`` ``"drop"`\
`  ``)`` ``|>`\
`  `[`arrange`](https://dplyr.tidyverse.org/reference/arrange.html)`(`[`desc`](https://dplyr.tidyverse.org/reference/desc.html)`(``prop_multistate``)``)`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``)`

    # A tibble: 24 × 5
       ifsac_category      outbreaks multistate prop_multistate confirmed_multistate
       <fct>                   <int>      <int>           <dbl>                <int>
     1 Nuts-seeds                 33         25          0.758                    25
     2 Sprouts                    57         34          0.596                    34
     3 Vegetable Row Crops       284         76          0.268                    76
     4 Fruits                    287         69          0.240                    69
     5 Seeded Vegetables         157         35          0.223                    35
     6 Herbs                      81          8          0.0988                    8
     7 Beef                      750         67          0.0893                   66
     8 Root/Underground           90          8          0.0889                    8
     9 Dairy                     398         34          0.0854                   34
    10 Fungi                      48          4          0.0833                    4
    11 Oils-sugars                13          1          0.0769                    1
    12 Mollusks                  481         32          0.0665                   29
    13 Chicken                   620         35          0.0565                   35
    14 Turkey                    217         12          0.0553                   12
    15 Game                       38          2          0.0526                    2
    16 Eggs                      204          8          0.0392                    8
    17 Grains-beans              214          7          0.0327                    7
    18 Pork                      370         12          0.0324                   12
    19 Other                     194          4          0.0206                    4
    20 Crustaceans               117          2          0.0171                    2
    21 Fish                     1067         15          0.0141                   14
    22 Other Aquatic Anim…        14          0          0                         0
    23 Other Meat                 19          0          0                         0
    24 Other Poultry              13          0          0                         0

Multistate outbreaks accounted for 34 of 57 outbreaks involving sprouts
(59.6%) and 25 of 33 involving nuts-seeds (75.8%), compared with 15 of
1,067 involving fish (1.4%). All 59 multistate outbreaks involving
sprouts or nuts-seeds had a documented confirmed cause.

### Sensitivity Analysis

I refit the adjusted model twice. First, I restricted the analysis to
the 4,791 outbreaks with a recorded etiology status. This comparison
asks how often a cause was confirmed among reports that listed a
suspected or confirmed cause. Second, I excluded the 490 multistate
outbreaks from the original sample, leaving 5,276 outbreaks. I kept
reports with missing status in this second analysis.

Code

\
`# exclude outbreaks with missing etiology status`\
`m5`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``ifsac_category`` ``+`` ``year`` ``+`\
`            `[`log2`](https://rdrr.io/r/base/Log.html)`(``illnesses``)`` ``+`` ``region``,`\
`          family ``=`` ``binomial``,`\
`          data ``=`` ``model_data``,`\
`          subset ``=`` ``!`[`is.na`](https://rdrr.io/r/base/NA.html)`(``etiology_status``)``)`\
\
`# exclude multistate outbreaks`\
`m6`` ``<-`` `[`glm`](https://rdrr.io/r/stats/glm.html)`(``confirmed`` ``~`` ``ifsac_category`` ``+`` ``year`` ``+`\
`            `[`log2`](https://rdrr.io/r/base/Log.html)`(``illnesses``)`` ``+`` ``region``,`\
`          family ``=`` ``binomial``,`\
`          data ``=`` ``model_data``,`\
`          subset ``=`` ``state`` ``!=`` ``"Multistate"``)`

Code

\
`# compare primary and sensitivity analyses`\
`sensitivity_comparison`` ``<-`` `[`tibble`](https://tibble.tidyverse.org/reference/tibble.html)`(`\
`  category ``=`` `[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_adj``)``,`\
`  primary ``=`` ``or_adj``[``, ``1``]``,`\
`  exclude_missing ``=`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`coef`](https://rdrr.io/r/stats/coef.html)`(``m5``)``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_adj``)``]``)``,`\
`  exclude_multistate ``=`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`coef`](https://rdrr.io/r/stats/coef.html)`(``m6``)``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_adj``)``]``)`\
`)`` ``|>`\
`  `[`mutate`](https://dplyr.tidyverse.org/reference/mutate.html)`(`\
`    category ``=`` `[`sub`](https://rdrr.io/r/base/grep.html)`(``"ifsac_category"``, ``""``, ``category``)``,`\
`    `[`across`](https://dplyr.tidyverse.org/reference/across.html)`(`[`where`](https://tidyselect.r-lib.org/reference/where.html)`(``is.numeric``)``, ``~`` `[`round`](https://rdrr.io/r/base/Round.html)`(``.x``, ``3``)``)`\
`  ``)`\
\
`sensitivity_comparison`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``Inf``, width ``=`` ``Inf``)`

    # A tibble: 23 × 4
       category              primary exclude_missing exclude_multistate
       <chr>                   <dbl>           <dbl>              <dbl>
     1 Beef                    0.137           0.19               0.136
     2 Chicken                 0.173           0.241              0.172
     3 Crustaceans             0.125           0.272              0.125
     4 Dairy                   0.421           0.408              0.416
     5 Eggs                    0.896           1.25               0.89
     6 Fruits                  0.219           0.252              0.214
     7 Fungi                   0.329           0.311              0.326
     8 Game                    2.02            1.39               2
     9 Grains-beans            0.041           0.048              0.04
    10 Herbs                   0.576           0.598              0.573
    11 Mollusks                0.154           0.162              0.158
    12 Nuts-seeds              0.113           0.178              0.09
    13 Oils-sugars             0.136           0.523              0.134
    14 Other                   0.131           0.146              0.13
    15 Other Aquatic Animals   0.98            1.87               0.98
    16 Other Meat              0.746           1.59               0.74
    17 Other Poultry           0.193           0.155              0.192
    18 Pork                    0.179           0.217              0.177
    19 Root/Underground        0.072           0.093              0.071
    20 Seeded Vegetables       0.128           0.18               0.125
    21 Sprouts                 0.923           2.47               0.893
    22 Turkey                  0.126           0.174              0.124
    23 Vegetable Row Crops     0.156           0.18               0.152

Excluding outbreaks with missing status moved four estimates across 1. I
checked the confidence intervals for these four comparisons with fish.

Code

\
`# compare the intervals for the four estimates that crossed 1`\
`or_known`` ``<-`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`cbind`](https://rdrr.io/r/base/cbind.html)`(``OR ``=`` `[`coef`](https://rdrr.io/r/stats/coef.html)`(``m5``)``, `[`confint.default`](https://rdrr.io/r/stats/confint.html)`(``m5``)``)``)`\
`or_known`` ``<-`` ``or_known``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_adj``)``, ``]`\
\
`# identify estimates on opposite sides of 1`\
`crossed`` ``<-`` ``(``or_adj``[``, ``"OR"``]`` ``<`` ``1`` ``&`` ``or_known``[``, ``"OR"``]`` ``>`` ``1``)`` ``|`\
`           ``(``or_adj``[``, ``"OR"``]`` ``>`` ``1`` ``&`` ``or_known``[``, ``"OR"``]`` ``<`` ``1``)`\
[`round`](https://rdrr.io/r/base/Round.html)`(``or_adj``[``crossed``, ``]``, ``3``)`

                                           OR 2.5 % 97.5 %
    ifsac_categoryEggs                  0.896 0.586  1.372
    ifsac_categoryOther Aquatic Animals 0.980 0.214  4.486
    ifsac_categoryOther Meat            0.746 0.207  2.696
    ifsac_categorySprouts               0.923 0.295  2.881

Code

\
[`round`](https://rdrr.io/r/base/Round.html)`(``or_known``[``crossed``, ``]``, ``3``)`

                                           OR 2.5 % 97.5 %
    ifsac_categoryEggs                  1.248 0.701  2.224
    ifsac_categoryOther Aquatic Animals 1.870 0.238 14.659
    ifsac_categoryOther Meat            1.593 0.205 12.350
    ifsac_categorySprouts               2.471 0.322 18.977

For eggs, other aquatic animals, other meat, and sprouts, the 95% CIs
included 1 in both analyses. For instance, the OR for sprouts increased
from 0.92 to 2.47, but the interval in the restricted sample ranged from
0.32 to 18.98. With so much uncertainty, the direction of this
association is difficult to determine.

Excluding multistate outbreaks had relatively little impact on most
estimates. For example, the OR for sprouts changed from 0.923 to 0.893,
and the OR for grains-beans changed from 0.041 to 0.040. The primary
model already accounted for multistate status as a separate geographic
group.

I repeated the overall likelihood ratio test for food category within
each restricted sample.

Code

\
`# reduced model for reports with a recorded status`\
`m5_reduced`` ``<-`` `[`update`](https://rdrr.io/r/stats/update.html)`(``m5``, ``.`` ``~`` ``.`` ``-`` ``ifsac_category``)`\
\
`# reduced model for reports excluding multistate outbreaks`\
`m6_reduced`` ``<-`` `[`update`](https://rdrr.io/r/stats/update.html)`(``m6``, ``.`` ``~`` ``.`` ``-`` ``ifsac_category``)`\
\
`# LRTs`\
[`anova`](https://rdrr.io/r/stats/anova.html)`(``m5_reduced``, ``m5``, test ``=`` ``"LRT"``)`

    Analysis of Deviance Table

    Model 1: confirmed ~ year + log2(illnesses) + region
    Model 2: confirmed ~ ifsac_category + year + log2(illnesses) + region
      Resid. Df Resid. Dev Df Deviance  Pr(>Chi)
    1      4758     4839.1
    2      4735     4388.6 23   450.54 < 2.2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Code

\
[`anova`](https://rdrr.io/r/stats/anova.html)`(``m6_reduced``, ``m6``, test ``=`` ``"LRT"``)`

    Analysis of Deviance Table

    Model 1: confirmed ~ year + log2(illnesses) + region
    Model 2: confirmed ~ ifsac_category + year + log2(illnesses) + region
      Resid. Df Resid. Dev Df Deviance  Pr(>Chi)
    1      5244     6591.5
    2      5221     5871.1 23   720.35 < 2.2e-16 ***
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

Food category remained associated with documented confirmation in both
restricted samples ($`G^2 = 450.54`$ after excluding missing statuses
and $`G^2 = 720.35`$ after excluding multistate outbreaks, each with 23
degrees of freedom and $`p < 0.001`$).

### Model Diagnostics

I assumed that each doubling of outbreak size was associated with the
same change in the log odds of confirmation. To check for curvature, I
added a quadratic term for log-transformed outbreak size and compared
the two models.

Code

\
`m_quad`` ``<-`` `[`update`](https://rdrr.io/r/stats/update.html)`(``m4``, ``.`` ``~`` ``.`` ``+`` `[`I`](https://rdrr.io/r/base/AsIs.html)`(`[`log2`](https://rdrr.io/r/base/Log.html)`(``illnesses``)``^``2``)``)`\
[`anova`](https://rdrr.io/r/stats/anova.html)`(``m4``, ``m_quad``, test ``=`` ``"LRT"``)`

    Analysis of Deviance Table

    Model 1: confirmed ~ ifsac_category + year + log2(illnesses) + region
    Model 2: confirmed ~ ifsac_category + year + log2(illnesses) + region +
        I(log2(illnesses)^2)
      Resid. Df Resid. Dev Df   Deviance Pr(>Chi)
    1      5710     5923.9
    2      5709     5923.9  1 1.6623e-06    0.999

The quadratic term did little to improve model fit ($`p = 0.999`$), so I
retained the simpler model. This check addresses quadratic curvature
only.

I also used Cook’s distance to identify the observation with the
greatest estimated influence on the fitted model. I then refit the model
without that observation to see how much the food category estimates
changed.

Code

\
`cook`` ``<-`` `[`cooks.distance`](https://rdrr.io/r/stats/influence.measures.html)`(``m4``)`\
`i`` ``<-`` `[`which.max`](https://rdrr.io/r/base/which.min.html)`(``cook``)`\
[`max`](https://rdrr.io/r/base/Extremes.html)`(``cook``)`

    [1] 0.00999255

Code

\
`model_data``[``i``, `[`c`](https://rdrr.io/r/base/c.html)`(``"ifsac_category"``, ``"year"``, ``"illnesses"``, ``"confirmed"``)``]`

    # A tibble: 1 × 4
      ifsac_category        year  illnesses confirmed
      <fct>                 <fct>     <int>     <dbl>
    1 Other Aquatic Animals 2016          3         0

Code

\
`# leave out this report for diagnostic only`\
`m_check`` ``<-`` `[`update`](https://rdrr.io/r/stats/update.html)`(``m4``, data ``=`` ``model_data``[``-``i``, ``]``)`\
`or_check`` ``<-`` `[`exp`](https://rdrr.io/r/base/Log.html)`(`[`coef`](https://rdrr.io/r/stats/coef.html)`(``m_check``)``[`[`rownames`](https://rdrr.io/r/base/colnames.html)`(``or_adj``)``]``)`\
\
[`tibble`](https://tibble.tidyverse.org/reference/tibble.html)`(`\
`  category ``=`` ``adj_df``$``category``,`\
`  primary ``=`` ``adj_df``$``OR``,`\
`  without_one ``=`` ``or_check``,`\
`  difference ``=`` `[`abs`](https://rdrr.io/r/base/MathFun.html)`(``primary`` ``-`` ``without_one``)`\
`)`` ``|>`\
`  `[`arrange`](https://dplyr.tidyverse.org/reference/arrange.html)`(`[`desc`](https://dplyr.tidyverse.org/reference/desc.html)`(``difference``)``)`` ``|>`\
`  `[`head`](https://rdrr.io/r/utils/head.html)`(``3``)`

    # A tibble: 3 × 4
      category              primary without_one difference
      <chr>                   <dbl>       <dbl>      <dbl>
    1 Other Aquatic Animals   0.980       2.02    1.04
    2 Herbs                   0.576       0.577   0.000425
    3 Other Meat              0.746       0.746   0.000338

The largest Cook’s distance was 0.010. The report involved one of only
14 outbreaks in the Other Aquatic Animals category. Omitting it changed
that category’s OR from 0.98 to 2.02, while the other 22 ORs changed by
less than 0.01 each. I kept this report in the primary analysis since I
had no evidence that it was recorded incorrectly.

## Discussion and Limitations

Among reported outbreaks with a single identified food category, the
odds of documenting a confirmed cause differed by category even after
accounting for year, outbreak size, and geography. The comparison
between grains-beans and fish was particularly consistent. The adjusted
OR was 0.041 in the primary analysis, 0.048 when I excluded outbreaks
with missing statuses, and 0.040 when I excluded multistate outbreaks.

I was initially surprised that sprouts had the highest observed
proportion of confirmed causes, yet the adjusted OR relative to fish was
close to 1. The outbreaks involving these two foods differed
considerably in size and in how often they involved multiple states. The
adjusted analysis compares outbreaks with similar characteristics. Only
23 outbreaks involving sprouts occurred in a single jurisdiction. The
wide interval for sprouts leaves room for both lower and higher odds of
confirmation relative to fish. The changes in the ORs alone cannot
establish why the estimates differed.

### Who is represented in this analysis?

Only 5,766 of the 24,729 foodborne outbreaks in the dataset had a single
identified food category. An investigation that identifies the food
involved may also be more likely to identify a cause. Additionally,
reporting practices vary across states ([White et al.
2022](#ref-White2022)). Grouping states into regions cannot account for
all of these differences. Consequently, my findings apply most directly
to reported outbreaks with a single identified food category. These data
cannot tell us how likely someone is to become ill after eating a
particular food.

### What does a missing status mean?

For the 975 outbreaks with missing status, I could not distinguish a
cause that investigators never confirmed from one that was confirmed but
never recorded. This distinction is especially important when comparing
categories with very different proportions of missing etiology statuses.
Restricting the analysis to recorded statuses changes which outbreaks
are included and may introduce selection bias. A useful next step would
be to determine whether the original investigation records distinguish
these two situations.

### Precision and interpretation

I treated outbreaks as independent observations and assumed a common
food category association across years, outbreak sizes, and geographic
groups. Reports from the same jurisdiction may share investigation
practices, which could affect the precision of the estimates. Some food
categories were also represented by very few outbreaks, as illustrated
by the influence of one report on the estimate for Other Aquatic
Animals.

I made 23 comparisons with fish and did not adjust the individual
confidence intervals for multiple comparisons. I therefore place more
weight on the overall test of food category and treat the individual
comparisons as exploratory. The results support an association with
documented confirmation, but they do not establish that the food itself
makes a cause easier or harder to confirm.

## References

Dewey-Mattia, Daniel, Karunya Manikonda, Aron J. Hall, Matthew E. Wise,
and Samuel J. Crowe. 2018. “Surveillance for Foodborne Disease Outbreaks
— United States, 2009–2015.” *MMWR Surveillance Summaries* 67 (10):
1–11. <https://doi.org/10.15585/mmwr.ss6710a1>.

White, Alice E., Alexandra R. Tillman, Craig Hedberg, et al. 2022.
“Foodborne Illness Outbreaks Reported to National Surveillance, United
States, 2009–2018.” *Emerging Infectious Diseases* 28 (6): 1117–27.
<https://doi.org/10.3201/eid2806.211555>.
