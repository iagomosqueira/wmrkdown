# working_document.R - DESC
# wmrkdown/R/working_document.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2

#' Custom report format
#'
#' A `bookdown` PDF output format with numbered sections, a table of contents
#' and a custom page header.
#'
#' @param left_header Text for the left page header. Default: "".
#' @param right_header Text for the right page header. Default: "".
#' @param float_barrier Logical. If `TRUE`, adds the `placeins` package to the
#' LaTeX preamble, which prevents floats from moving past section boundaries.
#' @param ... Additional arguments passed to [bookdown::pdf_document2()].
#'
#' @return An `rmarkdown` output format.
#'
#' @export
working_document <- function(left_header = "", right_header = "",
  float_barrier = TRUE, ...) {

  includes <- rmarkdown::includes(
    in_header = header_file(left_header, right_header, float_barrier)
  )

  bookdown::pdf_document2(
    toc = TRUE,
    number_sections = TRUE,
    fig_caption = TRUE,
    latex_engine = "pdflatex",
    includes = includes,
    ...
  )
}

header_file <- function(left, right, float_barrier = TRUE) {

  tf <- tempfile(fileext = ".tex")

  writeLines(
    c(
      if (isTRUE(float_barrier)) "\\usepackage[section]{placeins}",
      "\\usepackage{fancyhdr}",
      "\\pagestyle{fancy}",
      paste0("\\fancyhead[L]{", left, "}"),
      paste0("\\fancyhead[R]{", right, "}")
    ),
    tf
  )

  return(tf)
}
