# Food Category and Etiology Confirmation in U.S. Foodborne Disease Outbreaks

## Abstract

## Background and Motivation

## Data Source and Preparation

The `waterborne` dataset used in this analysis comes from the Centers
for Disease Control and Prevention’s (CDC) [National Outbreak Reporting
System (NORS)](https://www.cdc.gov/nors/). Health departments report
information from outbreak investigations to the CDC. This information
includes the mode of transmission, suspected or confirmed causative
agents, number of illnesses, etc., of each outbreak.

Although the dataset is named `waterborne`, it contains information on
outbreaks involving several different modes of transmission. For the
purposes of this analysis, I am particularly interested in foodborne
disease outbreaks and the relationship between food category and the
probability of having a confirmed etiology.

Code

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`tidyverse`](https://tidyverse.tidyverse.org)`)`\
[`data`](https://rdrr.io/r/utils/data.html)`(``"waterborne"``, package ``=`` ``"finalproject"``)`

Code

\
`# some investigation into the dataset and how it's structured`\
[`class`](https://rdrr.io/r/base/class.html)`(``waterborne``)`\
[`length`](https://rdrr.io/r/base/length.html)`(``waterborne``)`\
[`str`](https://rdrr.io/r/utils/str.html)`(``waterborne``, max.level ``=`` ``1``, list.len ``=`` ``5``)`\
\
`waterborne``[[``1``]``]`\
`waterborne``[[``10000``]``]`\
`waterborne``[[``50000``]``]`\
\
[`unique`](https://rdrr.io/r/base/unique.html)`(`[`unlist`](https://rdrr.io/r/base/unlist.html)`(`[`lapply`](https://rdrr.io/r/base/lapply.html)`(``waterborne``, ``names``)``)``)`

From this, we have found a few things:

- The dataset is a list of 66,713 lists, each a reported outbreak.
- There are 23 distinct variables across all observations.
- Even numerical values are stored as character strings.
- Some outbreaks have multiple potential causative agents.

The following code will make a tidy dataset of the variables of interest
for the analysis:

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
between 1971 to 2023, each with a unique ID number. The most common mode
of transmission is person-to-person (32,414 of reported outbreaks),
followed by foodborne transmission (24,729 of reported outbreaks).

Notably, there is a considerable amount of missing data for
`ifsac_category`. However, this variable is specific to foodborne
outbreaks, so it is not unexpected that a large proportion of these
values are missing. For clarity, I would like to investigate the extent
of missingness among foodborne outbreaks specifically.

### Distribution of Food Categories

Code

\
`# just foodborne outbreaks with an identified food category`\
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
multiple suspected or confirmed causative agents. A definition for what
constitutes a “confirmed etiology” at the outbreak level will likely be
necessary.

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
`# missing etiology statuses (stati?)`\
`foodborne_single`` ``|>`\
`  `[`filter`](https://dplyr.tidyverse.org/reference/filter.html)`(`[`is.na`](https://rdrr.io/r/base/NA.html)`(``etiology_status``)``)`` ``|>`\
`  `[`count`](https://dplyr.tidyverse.org/reference/count.html)`(``etiology``, sort ``=`` ``TRUE``)`` ``|>`\
`  `[`print`](https://rdrr.io/r/base/print.html)`(``n ``=`` ``20``)`

    # A tibble: 1 × 2
      etiology     n
      <chr>    <int>
    1 <NA>       975

Of the 5,766 remaining outbreaks, 975 (16.9%) have a missing etiology
status. Upon further investigation, we see that all 975 of these
observations also have a missing etiology. This is suggestive that a
causative agent was not identified for these outbreaks, although failure
of reporting is also a possibility.

Additionally, some outbreaks have multiple causative agents with varying
confirmation statuses. Given that I am interested in whether an outbreak
has a confirmed etiology, I will consider an outbreak to have a
confirmed etiology if *at least one* of its causative agents is
confirmed.

### Defining the Analytical Sample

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

Code

\
`# summ stats by food category`\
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

Code

\
`category_summary`` ``|>`\
`  `[`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)`(`[`aes`](https://ggplot2.tidyverse.org/reference/aes.html)`(``x ``=`` ``proportion``,`\
`             y ``=`` `[`reorder`](https://rdrr.io/r/stats/reorder.factor.html)`(``ifsac_category``, ``proportion``)``)``)`` ``+`\
`  `[`geom_col`](https://ggplot2.tidyverse.org/reference/geom_bar.html)`(``fill ``=`` ``"steelblue"``)`` ``+`\
`  `[`geom_vline`](https://ggplot2.tidyverse.org/reference/geom_abline.html)`(`\
`    xintercept ``=`` `[`mean`](https://rdrr.io/r/base/mean.html)`(``foodborne_final``$``confirmed``)``,`\
`    linetype ``=`` ``"dashed"``,`\
`    color ``=`` ``"red"`\
`  ``)`` ``+`\
`  `[`scale_x_continuous`](https://ggplot2.tidyverse.org/reference/scale_continuous.html)`(`\
`    limits ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``0``, ``1``)`\
`  ``)`` ``+`\
`  `[`labs`](https://ggplot2.tidyverse.org/reference/labs.html)`(`\
`    title ``=`` ``"Etiology Confirmation by Food Category"``,`\
`    subtitle ``=`` ``"Dashed line is overall confirmation proportion (62.6%)"``,`\
`    x ``=`` ``"Proportion with confirmed etiology"``,`\
`    y ``=`` ``"IFSAC food category"`\
`  ``)`` ``+`\
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`

![](waterborne_files/figure-html/unnamed-chunk-9-1.png)

Proportion of reported foodborne outbreaks with a documented confirmed
etiology by IFSAC food category.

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

------------------------------------------------------------------------

Given the considerable variation in sample sizes across food categories,
I calculated 95% binomial confidence intervals for the proportion of
outbreaks with a confirmed etiology within each food category using the
[`binom.test()`](https://rdrr.io/r/stats/binom.test.html) function.

Code

\
`# calc 95% (binomial) ci's for each food category`\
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

![](waterborne_files/figure-html/unnamed-chunk-11-1.png)

Proportion of outbreaks with a documented confirmed etiology by IFSAC
food category, with 95% binomial confidence intervals.

### Missing Etiology Status by Food Category

Code

\
`# prop of missing etiology stati by food category`\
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

Given my definition of outbreaks with missing etiology statuses as
having no documented confirmed etiology, differences in missingness
across food categories may influence the results of analysis. This
heightens the importance of sensitivity analysis following primary
investigation to see the extent to which findings depend on this
definition.

### Distribution of Potential Covariates

Code

\
`# dist of continuous covars`\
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

Although I initially considered adjusting for state, there is
considerable variation in the number of reported outbreaks across
states. Additionally, 490 outbreaks are classified as “multistate”,
complicating the interpretation of this variable. Thus, I have elected
to initially exclude state from my regression models.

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
`  `[`theme_minimal`](https://ggplot2.tidyverse.org/reference/ggtheme.html)`(``)`

![](waterborne_files/figure-html/unnamed-chunk-16-1.png)

## Statistical Analysis

## Results

## Discussion and Limitations

## References
