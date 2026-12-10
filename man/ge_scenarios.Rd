\name{ge_scenarios}
\alias{ge_scenarios}
\title{Compare weighted Grand Exchange production scenarios}
\usage{ge_scenarios(scenarios, lower_probability = 0.10)}
\arguments{
  \item{scenarios}{A data frame with one row for each possible combination of price and throughput. Required columns are \code{scenario}, \code{weight}, \code{sale_gp}, \code{units_per_batch}, \code{cost_gp_per_batch}, \code{batches_per_hour}, and \code{taxable}.}
  \item{lower_probability}{A number greater than zero and at most one. Defaults to 0.10.}
}
\description{Computes hourly after-fee profit for the supplied scenarios and summarizes the discrete probability distribution.}
\details{
Scenario names must be unique, weights must be positive and finite, and prices, quantities, costs and throughput must be whole numbers. \code{units_per_batch} must be positive. The taxable flag is logical and supplied by the caller. The standard fee is the floor of sale price divided by 50, capped at five million GP per sold unit. Each row describes a route with one output item type and includes all input and operating costs in the supplied cost. The lower quantile is the smallest modeled result whose cumulative probability reaches \code{lower_probability}.
}
\value{A list containing per-scenario probabilities and GP amounts, weighted mean GP per hour, probability of negative GP per hour, requested cumulative probability and corresponding hourly gain.}
\seealso{\href{https://scapeprofit.com/money-making/}{live OSRS money making calculator}}
\examples{
ge_scenarios(data.frame(
    scenario = c("quick", "slow"), weight = c(3, 1),
    sale_gp = c(1100, 940), units_per_batch = c(1, 1),
    cost_gp_per_batch = c(820, 970), batches_per_hour = c(200, 120),
    taxable = c(TRUE, TRUE)
))
}
