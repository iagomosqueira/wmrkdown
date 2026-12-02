# wmr.R - WMR Word output for Quarto and R Markdown documents
# wmrkdown/R/wmr.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2

# wmr_asset {{{

# Path to a file shipped in inst/wmr (reference.docx, wmr.lua, wur.png)
wmr_asset <- function(file) {
  system.file("wmr", file, package = "wmrkdown", mustWork = TRUE)
}

# }}}

# wmr_render {{{

#' Render a Quarto document to the WMR Word style
#'
#' Renders a `.qmd` file to Word with the WMR reference document and the WMR
#' Lua filter, both taken from the installed package. Cover, colophon and back
#' matter are filled from the YAML front matter (`title`, `subtitle`, `author`,
#' `report_number`, `place`, `month`, `year`, `keywords`, ...). No `_extensions`
#' folder or other template files need to exist in the project.
#'
#' @param input Path to the `.qmd` file. An `.Rmd` file is passed on to
#'   [wmreport()] and [rmarkdown::render()] instead.
#' @param ... Further arguments passed to [quarto::quarto_render()] (or to
#'   [rmarkdown::render()] for an `.Rmd` file).
#'
#' @return The path of the rendered Word file, invisibly.
#'
#' @seealso [wmreport()] for R Markdown documents.
#'
#' @examples
#' \dontrun{
#' # new Quarto report from the package template (creates ./myreport/myreport.qmd)
#' qmd_wmreport("myreport", dir = "myreport")
#' wmr_render("myreport/myreport.qmd")
#'
#' # existing report, using the package reference doc and filter
#' wmr_render("report/report.qmd")
#' }
#' @export
wmr_render <- function(input, ...) {
  if (tolower(tools::file_ext(input)) == "rmd") {
    rmarkdown::render(input, output_format = wmreport(), ...)
    return(invisible(sub("\\.[Rr][Mm][Dd]$", ".docx", input)))
  }
  if (!requireNamespace("quarto", quietly = TRUE))
    stop("Package 'quarto' is required for wmr_render()", call. = FALSE)
  dir <- dirname(input)
  stem <- sub("\\.qmd$", "", basename(input))
  # working folders created by this render are removed afterwards; any that
  # existed before are left alone
  work <- file.path(dir, c(".quarto", paste0(stem, "_files")))
  existed <- dir.exists(work)
  on.exit(unlink(work[!existed], recursive = TRUE), add = TRUE)
  quarto::quarto_render(input, output_format = "docx",
    metadata = list(format = list(docx = list(
      "reference-doc" = wmr_asset("reference.docx"),
      filters = list(wmr_asset("wmr.lua"))))),
    ...)
  invisible(sub("\\.qmd$", ".docx", input))
}

# }}}

# wmreport {{{

#' WMR Word output format for R Markdown documents
#'
#' A `bookdown` Word output format (for figure and table numbering) with the
#' same WMR reference document and Lua filter as [wmr_render()]. Use it as the
#' `output_format` of [rmarkdown::render()]:
#'
#' ```r
#' # new R Markdown report from the package template (creates ./myreport/)
#' rmarkdown::draft("myreport", template = "wmreport", package = "wmrkdown",
#'   create_dir = TRUE)
#' # render the new report
#' rmarkdown::render("myreport/myreport.Rmd", output_format = wmreport())
#' ```
#'
#' @param number_sections Number the headings. Default `FALSE`, as in the WMR template.
#' @param ... Further arguments passed to [bookdown::word_document2()].
#'
#' @return An `rmarkdown` output format.
#'
#' @seealso [wmr_render()] for Quarto documents.
#' @export
wmreport <- function(number_sections = FALSE, ...) {
  bookdown::word_document2(
    number_sections = number_sections,
    reference_docx = wmr_asset("reference.docx"),
    pandoc_args = c("--lua-filter", wmr_asset("wmr.lua")),
    ...)
}

# }}}
