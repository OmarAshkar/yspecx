test_that("ysx_plt_relab uses a specification namespace when domain is set", {
  spec <- yspec::ys_load(test_path("fixtures", "namespace.yaml"))
  plot <- ggplot2::ggplot(
    data.frame(AGE = 35, WEIGHT = 65),
    ggplot2::aes(AGE, WEIGHT)
  ) +
    ggplot2::geom_point()

  default <- ysx_plt_relab(plot, spec, label_type = "long")
  expect_identical(default$labels$x, "Age (years)")

  result <- ysx_plt_relab(plot, spec, label_type = "long", domain = "plot")
  expect_identical(result$labels$x, "Age is in years (years)")
  expect_identical(result$labels$y, "Body weight (kg)")
  expect_identical(spec$AGE$long, "Age")
})

test_that("domain requires spec and a known namespace", {
  plot <- ggplot2::ggplot(data.frame(AGE = 35), ggplot2::aes(AGE)) +
    ggplot2::geom_histogram(bins = 5)
  spec <- yspec::ys_load(test_path("fixtures", "namespace.yaml"))

  expect_error(
    ysx_plt_relab(plot, domain = "plot"),
    "`domain` requires `spec`",
    fixed = TRUE
  )
  expect_error(ysx_plt_relab(plot, spec, domain = "unknown"), "unknown")
})

test_that("parse = 'exp' turns titles into expressions", {
  spec <- yspec::ys_load(test_path("fixtures", "namespace.yaml"))
  plot <- ggplot2::ggplot(
    data.frame(AGE = 35, WEIGHT = 65),
    ggplot2::aes(AGE, WEIGHT)
  ) +
    ggplot2::geom_point()

  result <- ysx_plt_relab(plot, spec, parse = "exp")
  expect_type(result$labels$x, "expression")
  expect_identical(result$labels$x[[1]], "AGE (years)")
  expect_type(ysx_plt_relab(plot, spec)$labels$x, "character")
})

test_that("parse = 'tex' converts titles with latex2exp", {
  skip_if_not_installed("latex2exp")
  spec <- yspec::ys_load(test_path("fixtures", "namespace.yaml"))
  plot <- ggplot2::ggplot(
    data.frame(AGE = 35, WEIGHT = 65),
    ggplot2::aes(AGE, WEIGHT)
  ) +
    ggplot2::geom_point()

  result <- ysx_plt_relab(plot, spec, parse = "tex")
  expect_type(result$labels$y, "expression")
  expect_identical(
    result$labels$y,
    latex2exp::TeX("WEIGHT (kg)")
  )
})

test_that("parse rejects unknown values", {
  spec <- yspec::ys_load(test_path("fixtures", "namespace.yaml"))
  plot <- ggplot2::ggplot(data.frame(AGE = 35), ggplot2::aes(AGE)) +
    ggplot2::geom_histogram(bins = 5)

  expect_error(ysx_plt_relab(plot, spec, parse = "html"), "should be one of")
})
