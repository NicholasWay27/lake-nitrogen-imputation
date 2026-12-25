# What changes when almost half the nitrogen readings are missing?

Only 3,962 of 8,758 lakes had complete measurements on all eight fields. An analysis limited to those lakes would leave out more than half the sample. I compared that estimate with one that accounts for missing outcomes and predictors.

**For a 10 percentage point difference in agricultural land share, the adjusted nitrogen difference rose from 188.9 to 200.8 after imputation.** The interval also got wider. Between-imputation uncertainty outweighed the apparent gain from including more lakes.

![The adjusted estimate ranges from 183.2 to 218.4 when imputed nitrogen values are scaled by 0.8 or 1.2.](figure.svg)

| Analysis | Adjusted difference | Approximate 95% interval |
|---|---:|---:|
| Complete records | 188.9 | 173.0–204.8 |
| Chained imputation | 200.8 | 175.3–226.4 |
| Missing values 20% lower | 183.2 | 162.3–204.2 |
| Missing values 20% higher | 218.4 | 188.2–248.7 |

## What I changed from the course analysis

I used predictive mean matching and regression in Penn State STAT 580. In this extension I revisited the variance calculation and asked how strongly the estimate depends on the missing nitrogen values.

- **Scale.** The outcome is median total nitrogen. Agricultural share is a fraction, so I report one tenth of its coefficient. I adjusted for Secchi depth, area, maximum depth, pasture and forest shares, and shoreline development. The course extract is labeled LAGOS. Its concentration unit and measurement dates are unverified, so I retain its numeric scale.
- **Imputation.** Nitrogen was missing for 4,301 lakes. Several predictors were incomplete too. I used 20 independently initialized chains of ten sweeps each (seed 580). For each incomplete variable the procedure fits a regression on observed values, draws parameters and samples a donor from five nearby predicted means. I fitted the analysis model to each completed sample.
- **Pooling.** The earlier calculation omitted the finite-imputation adjustment. For 20 fits, I added 1.05 times the between-fit variance to the average within-fit variance. I used Rubin’s large-sample degrees of freedom for a t interval. Correcting that multiplier changes uncertainty only. The earlier estimate of about 194.3 also used a different donor implementation and five imputations.

## How far would the estimate move?

The primary model assumes the observed fields explain missingness. Scaling only imputed nitrogen values down or up by 20% gave estimates of 183.2 and 218.4. Both remain positive. Other missingness patterns could have larger effects.

The first and last ten chains gave 202.8 and 198.8. I’d use the [sweep summaries](results.md) to look for obvious drift, alongside further convergence checks. Spatial dependence, extreme values, separately imputed land shares and model-based standard errors all limit interpretation. The analysis estimates an association between lakes.

## Reproduce

Tested offline with R 4.5.3 and standard R packages. The renv lockfile records the environment. Run both commands from the repository root to regenerate the chart and report and run the tests.

```sh
Rscript --vanilla run.R
Rscript --vanilla tests.R
```

[summary.R](summary.R) holds coefficients, variances, counts and aggregate sweep diagnostics. The ordinary build reconstructs the pooled estimates and scenarios. Tests exercise the imputation pipeline on synthetic inputs and check the pooling formula against a hand calculation.

With authorized source access, pipe a numeric CSV with the eight columns listed in [prepare.R](prepare.R), in that order, into `Rscript --vanilla prepare.R check.R`. Exclude identifiers and coordinates. Use a fresh output path. This optional step reruns the chained imputations. Keep all raw or completed samples outside version control.

I used AI to help implement the R workflow and check the pooling arithmetic. The published inputs contain aggregate diagnostics and estimates. Lake identifiers and locations stay out of the analysis package.
