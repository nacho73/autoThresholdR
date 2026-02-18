#' Internal message dictionary
#' @keywords internal
.i18n_messages <- function(lang = "es") {

  msgs <- list(
    es = list(
      optimal = "Umbral óptimo encontrado.",
      no_solution = "No se encontró umbral que cumpla el criterio."
    ),
    en = list(
      optimal = "Optimal threshold found.",
      no_solution = "No threshold satisfied the constraint."
    )
  )

  if (!lang %in% names(msgs)) lang <- "en"
  msgs[[lang]]
}
