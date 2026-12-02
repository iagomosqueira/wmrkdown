# qmd_wmreport.R - Create a new WMR Quarto report file
# wmrkdown/R/qmd_wmreport.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2

# qmd_wmreport {{{

#' Create a new WMR Quarto report
#'
#' Writes a new Quarto (`.qmd`) report from the WMR report skeleton, ready to
#' be rendered to the WMR Word style with [wmr_render()]. For R Markdown
#' reports use `rmarkdown::draft()` with `template = "wmreport"`.
#'
#' @param file Character. Name of the report, without extension.
#'   Default: "report".
#' @param dir Character. Folder in which to create the file. Default: ".".
#' @param overwrite Logical. Whether to overwrite an existing file.
#'   Default: FALSE.
#'
#' @return Invisibly, the path of the created file.
#'
#' @examples
#' \dontrun{
#' qmd_wmreport("myreport", dir = "myreport")
#' wmr_render("myreport/myreport.qmd")
#' }
#'
#' @seealso [wmr_render()], [wmreport()]
#' @export
qmd_wmreport <- function(file = "report", dir = ".", overwrite = FALSE) {

  file <- sub("\\.qmd$", "", file)

  skeleton <- system.file("rmarkdown", "templates", "wmreport", "resources",
    "skeleton.qmd", package = "wmrkdown", mustWork = TRUE)

  out <- file.path(dir, paste0(file, ".qmd"))
  if (file.exists(out) && !overwrite)
    stop("File '", out, "' already exists; use overwrite = TRUE", call. = FALSE)

  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  lines <- gsub("<name>", file, readLines(skeleton), fixed = TRUE)
  writeLines(lines, out)

  invisible(out)
}

# }}}
