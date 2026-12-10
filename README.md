# Weighted Grand Exchange scenarios in R

The [live OSRS money making calculator](https://scapeprofit.com/money-making/)
can provide a starting quote and assumptions for an OSRS production route.
Use this R package to compare several combinations of price and throughput
using the same cost accounting. Assign weights yourself and keep the quote
time in your source notes. The package makes no network requests and requires
no account data.

Think of each row as one possible session. A poor outcome might combine fewer
batches with a lower sale price if low demand causes both. Give the scenario
its joint weight when both conditions tend to occur together.

## Example

```r
library(scapeprofitge)

cases <- data.frame(
  scenario = c("quick", "steady", "slow"),
  weight = c(2, 5, 3),
  sale_gp = c(1100, 1000, 940),
  units_per_batch = c(1, 1, 1),
  cost_gp_per_batch = c(820, 860, 970),
  batches_per_hour = c(240, 180, 120),
  taxable = c(TRUE, TRUE, TRUE)
)
result <- ge_scenarios(cases)
result$scenarios
result$expected_gp_per_hour
result$probability_of_loss
result$lower_gp_per_hour
```

The example returns modeled session rates of 61,920, 21,600 and −5,760
GP/h. The positive expected rate of 21,456 GP/h comes with a 30% probability
of loss under the supplied weights. The 10th percentile is −5,760 GP/h.
Treat those weights as planning assumptions unless you estimated them from
recorded sessions.

Set `taxable` from the output item's fee treatment. The tool rounds the 2%
fee down per unit and applies the five-million-GP cap. Put transport and
supplies into `cost_gp_per_batch` if they are included in your evaluation.
Use a batch with one output item type. Enter the number of units of that
type in `units_per_batch`.

## Install from a local source checkout

With R 4.1 or later, run `R CMD build .` and
`R CMD INSTALL scapeprofitge_0.1.0.tar.gz` in the package directory.
`Rscript tests/ge-scenarios.R` checks the installed package using fixed
inputs. See `?scapeprofitge::ge_scenarios` for the input contract.
