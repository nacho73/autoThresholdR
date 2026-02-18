#' Calibration report
#' @export
calibration_report <- function(y_true, p_hat, bins = 10, lang = "es") {

  breaks <- seq(0, 1, length.out = bins + 1)
  groups <- cut(p_hat, breaks = breaks, include.lowest = TRUE)

  df <- aggregate(cbind(y_true, p_hat), by = list(groups), FUN = mean)

  colnames(df) <- c("bin", "observed_rate", "mean_predicted")

  message <- ifelse(lang == "es",
                    "Reporte de calibración generado.",
                    "Calibration report generated.")

  list(
    message = message,
    bins = df
  )
}
