library(scapeprofitge)

input <- data.frame(
    scenario = c("quick", "steady", "slow"), weight = c(2, 5, 3),
    sale_gp = c(1100, 1000, 940), units_per_batch = c(1, 1, 1),
    cost_gp_per_batch = c(820, 860, 970), batches_per_hour = c(240, 180, 120),
    taxable = c(TRUE, TRUE, TRUE)
)

result <- ge_scenarios(input)
stopifnot(identical(result$scenarios$fee_gp_per_unit, c(22, 20, 18)),
          identical(result$scenarios$net_gp_per_hour, c(61920, 21600, -5760)),
          isTRUE(all.equal(result$expected_gp_per_hour, 21456)),
          isTRUE(all.equal(result$probability_of_loss, 0.30)),
          identical(result$lower_gp_per_hour, -5760),
          identical(ge_scenarios(input, 0.5)$lower_gp_per_hour, 21600),
          identical(ge_scenarios(input, 1)$lower_gp_per_hour, 61920))

boundary <- input
boundary$sale_gp <- c(49, 50, 300000000)
boundary$taxable <- c(TRUE, FALSE, TRUE)
boundary$weight <- rep(1e308, 3)
stopifnot(identical(ge_scenarios(boundary)$scenarios$fee_gp_per_unit,
                    c(0, 0, 5000000)))

invalid <- input
invalid$weight[1] <- 0
stopifnot(inherits(try(ge_scenarios(invalid), silent = TRUE), "try-error"))
invalid <- input
invalid$sale_gp[1] <- 2^53
stopifnot(inherits(try(ge_scenarios(invalid), silent = TRUE), "try-error"))
