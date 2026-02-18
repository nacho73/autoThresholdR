.compute_confusion <- function(y_true, p_hat, threshold) {

  pred <- ifelse(p_hat >= threshold, 1, 0)

  TP <- sum(pred == 1 & y_true == 1)
  FP <- sum(pred == 1 & y_true == 0)
  FN <- sum(pred == 0 & y_true == 1)
  TN <- sum(pred == 0 & y_true == 0)

  list(TP = TP, FP = FP, FN = FN, TN = TN)
}

.compute_metrics <- function(conf) {

  precision <- ifelse((conf$TP + conf$FP) == 0, 0,
                      conf$TP / (conf$TP + conf$FP))

  recall <- ifelse((conf$TP + conf$FN) == 0, 0,
                   conf$TP / (conf$TP + conf$FN))

  f1 <- ifelse((precision + recall) == 0, 0,
               2 * precision * recall / (precision + recall))

  list(
    precision = precision,
    recall = recall,
    f1 = f1
  )
}
