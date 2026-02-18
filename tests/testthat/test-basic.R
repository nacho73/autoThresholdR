test_that("opt_threshold returns sensible output", {
  set.seed(1)
  y <- rbinom(100, 1, 0.3)
  p <- pmin(pmax(y + rnorm(100, 0, 0.9), 0), 1)
  res <- opt_threshold(y, p, 100, 20, 120, 0, method = "maximize_profit", lang = "en")
  expect_true(is.list(res))
  expect_true(is.finite(res$threshold_opt))
  expect_true(length(res$confusion) == 4)
})

test_that("profit_curve structure", {
  set.seed(1)
  y <- rbinom(50, 1, 0.3)
  p <- pmin(pmax(y + rnorm(50, 0, 0.9), 0), 1)
  curv <- profit_curve(y, p, costs = list(tp=100, fp=20, fn=120, tn=0))
  expect_true(all(c("threshold","profit","TP","FP","FN","TN") %in% names(curv)))
})
