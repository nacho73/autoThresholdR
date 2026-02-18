#' Plot calibration bins
#'
#' @param calibration_obj Objeto devuelto por `calibration_report()`.
#' @param lang Idioma ("es" o "en").
#'
#' @return Un objeto ggplot.
#' @export
plot_calibration <- function(calibration_obj, lang = "es") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) {
    stop("Package 'ggplot2' is required for plotting.")
  }
  df <- calibration_obj$bins

  ggplot2::ggplot(df, ggplot2::aes(x = mean_predicted, y = observed_rate)) +
    ggplot2::geom_point() +
    ggplot2::geom_abline(intercept = 0, slope = 1, linetype = 2) +
    ggplot2::theme_minimal() +
    ggplot2::labs(
      title = ifelse(lang == "es", "Calibración (predicho vs observado)", "Calibration (predicted vs observed)"),
      x = ifelse(lang == "es", "Probabilidad media predicha", "Mean predicted probability"),
      y = ifelse(lang == "es", "Tasa observada", "Observed rate")
    )
}
