#' Plot profit curve
#' @export
plot_profit_curve <- function(curve_df, lang = "es") {

  library(ggplot2)

  ggplot(curve_df, aes(x = threshold, y = profit)) +
    geom_line(color = "steelblue", linewidth = 1) +
    theme_minimal() +
    labs(
      title = ifelse(lang == "es",
                     "Curva de ganancia vs umbral",
                     "Profit vs threshold"),
      x = "Threshold",
      y = "Profit"
    )
}
