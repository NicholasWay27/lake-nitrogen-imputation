# How sensitive is a lake nitrogen estimate to missing readings?

Only 3,962 of 8,758 lakes had all eight analysis fields. Does the association between agricultural land share and nitrogen change when we account for those gaps?

**A 10 percentage point increase in agricultural share was associated with 200.8 more nitrogen units after imputation**, compared with 188.9 among complete records. The imputed estimate has a wider interval despite using more records. The uncertainty between imputations accounts for most of its variance.

![The adjusted estimate ranges from 183.2 to 218.4 when imputed nitrogen values are scaled by 0.8 or 1.2.](figure.svg)

| Analysis | Adjusted difference | Approximate 95% interval |
|---|---:|---:|
| Complete records | 188.9 | 173.0–204.8 |
| Chained imputation | 200.8 | 175.3–226.4 |
| Missing values 20% lower | 183.2 | 162.3–204.2 |
| Missing values 20% higher | 218.4 | 188.2–248.7 |

## Model and sensitivity

The outcome is median total nitrogen. I adjusted for Secchi depth, lake area, maximum depth, pasture and forest shares and the shoreline development index. Agricultural share is coded as a fraction. The reported contrast is one tenth of the fitted coefficient. The physical concentration unit and observation dates remain unverified, so comparisons stay on the input scale.

There were 4,301 missing responses. Several predictors were incomplete too. The primary analysis assumes missingness can be explained by the observed fields. Twenty independently initialized chains use ten sweeps each, with seed 580. The base R implementation estimates an observed regression for each incomplete variable and draws regression parameters for missing rows. It randomly selects one of five nearby observed donors by predicted mean. The multivariable regression is fit separately on each completed sample.

For m estimates, total variance equals average within-fit variance plus (1 + 1/m) times the variance between estimates. The earlier five-imputation calculation omitted that multiplier. This implementation uses Rubin's large-sample degrees of freedom and a t interval. The original reported slope corresponds to approximately 194.3 on this scale. Differences in the donor implementation and number of chains affect the point estimate. Correcting the pooling formula alone affects uncertainty.

The first and last ten chains gave estimates of 202.8 and 198.8. The [sweep averages](results.md) check for gross drift without establishing convergence. Sensitivity scenarios multiply only the imputed nitrogen readings after completion. They illustrate departures from the primary assumption and do not bound every missingness mechanism.

Extreme values, spatial dependence, separately imputed land shares and model-based standard errors limit inference. This observational model cannot identify a causal effect of changes in land use.

## Reproduce

Run `Rscript --vanilla run.R` followed by `Rscript --vanilla tests.R` from the repository root. Tested with R 4.5.3. Only standard R packages are used. The local renv lockfile records the environment. The build runs offline and regenerates the chart and numerical report.

[summary.R](summary.R) holds coefficients, variances, counts and aggregate sweep diagnostics. The ordinary build reconstructs the pooled estimates and scenarios. Tests exercise the imputation pipeline on synthetic inputs and check the pooling formula against a hand calculation.

With authorized source access, pipe a numeric CSV with the eight columns listed in [prepare.R](prepare.R), in that order, into `Rscript --vanilla prepare.R check.R`. Exclude identifiers and coordinates. Use a fresh output path. This optional step reruns the chained imputations. Keep all raw or completed samples outside version control.

## Source and contribution

This is a new AI-assisted reanalysis of a Penn State STAT 580 missing-data exercise using a course extract labeled LAGOS. The course supplied the dataset. My coursework applied predictive mean matching and regression. The new pooling checks and sensitivity scenarios extend that work. The repository excludes row-level data, lake identifiers and assignment text.
