ge_scenarios <- function(scenarios, lower_probability = 0.10) {
    required <- c("scenario", "weight", "sale_gp", "units_per_batch",
                  "cost_gp_per_batch", "batches_per_hour", "taxable")
    if (!is.data.frame(scenarios) || !nrow(scenarios) ||
        anyDuplicated(names(scenarios)) || !all(required %in% names(scenarios))) {
        stop("scenarios must be a nonempty data frame with the documented columns",
             call. = FALSE)
    }

    labels <- scenarios$scenario
    if (!is.character(labels) || anyNA(labels) || any(!nzchar(trimws(labels))) ||
        anyDuplicated(labels)) {
        stop("scenario names must be unique and nonempty", call. = FALSE)
    }

    weights <- scenarios$weight
    if (!is.numeric(weights) || !is.null(dim(weights)) ||
        any(!is.finite(weights) | weights <= 0)) {
        stop("weights must be positive finite numbers", call. = FALSE)
    }
    if (!is.numeric(lower_probability) || length(lower_probability) != 1L ||
        !is.finite(lower_probability) || lower_probability <= 0 ||
        lower_probability > 1) {
        stop("lower_probability must be greater than zero and at most one",
             call. = FALSE)
    }

    taxable <- scenarios$taxable
    if (!is.logical(taxable) || !is.null(dim(taxable)) || anyNA(taxable)) {
        stop("taxable must contain TRUE or FALSE for each scenario", call. = FALSE)
    }

    sale <- whole_input(scenarios$sale_gp, "sale_gp")
    units <- whole_input(scenarios$units_per_batch, "units_per_batch", minimum = 1)
    cost <- whole_input(scenarios$cost_gp_per_batch, "cost_gp_per_batch")
    throughput <- whole_input(scenarios$batches_per_hour, "batches_per_hour")
    fee <- ifelse(taxable, pmin(floor(sale / 50), 5000000), 0)
    revenue <- (sale - fee) * units
    margin <- revenue - cost
    hourly <- margin * throughput
    if (any(revenue > max_whole_gp | abs(hourly) > max_whole_gp)) {
        stop("GP results exceed the exact whole-coin range", call. = FALSE)
    }

    # Scaling first keeps finite weights from overflowing when added.
    relative_weights <- weights / max(weights)
    if (any(relative_weights == 0)) {
        stop("weights are too far apart to normalize", call. = FALSE)
    }
    probability <- relative_weights / sum(relative_weights)
    order_by_profit <- order(hourly)
    cumulative <- cumsum(probability[order_by_profit])
    cumulative[length(cumulative)] <- 1
    lower_index <- if (lower_probability == 1) {
        order_by_profit[length(order_by_profit)]
    } else {
        order_by_profit[which(cumulative >= lower_probability)[1L]]
    }

    list(
        scenarios = data.frame(scenario = labels, probability = probability,
                               fee_gp_per_unit = fee, net_gp_per_batch = margin,
                               net_gp_per_hour = hourly),
        expected_gp_per_hour = sum(probability * hourly),
        probability_of_loss = sum(probability[hourly < 0]),
        lower_probability = lower_probability,
        lower_gp_per_hour = hourly[lower_index]
    )
}

max_whole_gp <- 2^53 - 1

whole_input <- function(values, name, minimum = 0) {
    if (!is.numeric(values) || !is.null(dim(values)) ||
        any(!is.finite(values) | values < minimum | values > max_whole_gp |
            values != floor(values))) {
        stop(sprintf("%s must contain whole numbers in the supported range", name),
             call. = FALSE)
    }
    as.numeric(values)
}
