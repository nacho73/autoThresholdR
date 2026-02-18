#' Optimal threshold selection
#'
#' @param y_true Vector (0/1) true labels
#' @param p_hat Vector predicted probabilities
#' @param gain_tp Gain per true positive
#' @param cost_fp Cost per false positive
#' @param cost_fn Cost per false negative
#' @param cost_tn Cost per true negative
#' @param method Optimization method
#' @param beta Beta parameter for F-beta
#' @param min_precision Minimum precision constraint
#' @param lang Language ("es" or "en")
#'
#' @export
opt_threshold <- function(y_true, p_hat,
                          gain_tp = 1,
                          cost_fp = 0,
                          cost_fn = 0,
                          cost_tn = 0,
                          method = "maximize_profit",
                          beta = 1,
                          min_precision = NULL,
                          lang = "es") {

  msgs <- .i18n_messages(lang)

  thresholds <- seq(0.01, 0.99, by = 0.01)

  results <- lapply(thresholds, function(t) {

    conf <- .compute_confusion(y_true, p_hat, t)
    metrics <- .compute_metrics(conf)

    profit <- conf$TP * gain_tp -
      conf$FP * cost_fp -
      conf$FN * cost_fn -
      conf$TN * cost_tn

    list(
      threshold = t,
      confusion = conf,
      metrics = metrics,
      profit = profit
    )
  })

  df <- data.frame(
    threshold = thresholds,
    profit = sapply(results, function(x) x$profit),
    f1 = sapply(results, function(x) x$metrics$f1),
    precision = sapply(results, function(x) x$metrics$precision),
    recall = sapply(results, function(x) x$metrics$recall)
  )

  if (method == "maximize_profit") {
    idx <- which.max(df$profit)
  } else if (method == "maximize_f1") {
    idx <- which.max(df$f1)
  } else if (method == "maximize_fbeta") {
    fbeta <- (1 + beta^2) *
      (df$precision * df$recall) /
      ((beta^2 * df$precision) + df$recall)
    idx <- which.max(fbeta)
  } else if (method == "max_recall_at_precision") {

    if (is.null(min_precision))
      stop("min_precision must be specified")

    eligible <- which(df$precision >= min_precision)

    if (length(eligible) == 0)
      stop(msgs$no_solution)

    idx <- eligible[which.max(df$recall[eligible])]
  } else {
    stop("Unknown method")
  }

  list(
    threshold_opt = df$threshold[idx],
    expected_profit = df$profit[idx],
    metrics_at_opt = df[idx, ],
    curve = df,
    explanation = msgs$optimal
  )
}
