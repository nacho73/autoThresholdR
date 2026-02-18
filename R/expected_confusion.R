#' Expected confusion matrix at a given threshold
#'
#' Compute TP/FP/FN/TN for a binary classifier given true labels, predicted
#' probabilities, and a threshold.
#'
#' @param y_true Vector binario (0 o 1) con la clase real.
#' @param p_hat Probabilidades predichas entre 0 y 1.
#' @param threshold Umbral de decisión (entre 0 y 1).
#'
#' @return Una lista con TP, FP, FN y TN.
#' @export
expected_confusion <- function(y_true, p_hat, threshold = 0.5) {
  y_true <- as.integer(y_true)
  pred <- ifelse(p_hat >= threshold, 1L, 0L)

  TP <- sum(pred == 1L & y_true == 1L)
  FP <- sum(pred == 1L & y_true == 0L)
  FN <- sum(pred == 0L & y_true == 1L)
  TN <- sum(pred == 0L & y_true == 0L)

  list(TP = TP, FP = FP, FN = FN, TN = TN)
}
