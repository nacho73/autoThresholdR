#' Calculate profit curve
#' @export
profit_curve <- function(y_true, p_hat,
                         gain_tp, cost_fp,
                         cost_fn, cost_tn = 0) {

  thresholds <- seq(0.01, 0.99, by = 0.01)

  profits <- sapply(thresholds, function(t) {
    conf <- .compute_confusion(y_true, p_hat, t)
    profit <- conf$TP * gain_tp -
      conf$FP * cost_fp -
      conf$FN * cost_fn -
      conf$TN * cost_tn
    profit
  })

  data.frame(
    threshold = thresholds,
    profit = profits
  )
}
