# use.R - Create new WMR documents from the package templates
# wmrkdown/R/use.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2

# use_wmr_template {{{

# Drafts an Rmd from a package template and sets the named arguments in `...`
# as YAML front matter fields
use_wmr_template <- function(template, file, create_dir, ...) {
  fields <- list(...)
  if (length(fields) && (is.null(names(fields)) || any(names(fields) == "")))
    stop("Arguments in '...' must be named YAML fields", call. = FALSE)

  base <- sub("\\.[Rr]md$", "", file)
  if (create_dir) {
    rmarkdown::draft(base, template = template, package = "wmrkdown",
      create_dir = TRUE, edit = FALSE)
    out <- file.path(base, paste0(basename(base), ".Rmd"))
  } else {
    out <- paste0(base, ".Rmd")
    rmarkdown::draft(out, template = template, package = "wmrkdown",
      create_dir = FALSE, edit = FALSE)
  }

  if (length(fields))
    set_yaml_fields(out, fields)

  invisible(out)
}

set_yaml_fields <- function(file, fields) {
  lines <- readLines(file, warn = FALSE)
  delim <- which(lines == "---")
  if (length(delim) < 2 || delim[1] != 1)
    stop("No YAML front matter in '", file, "'", call. = FALSE)

  # edit only the supplied keys, at any depth, so other front matter (inline R)
  # stays as written
  for (key in names(fields)) {
    start <- which(grepl(paste0("^\\s*", key, ":"), lines))
    start <- start[start > delim[1] & start < delim[2]]
    if (length(start)) {
      start <- start[1]
      indent <- nchar(sub("\\S.*$", "", lines[start]))
      end <- start
      while (end + 1 < delim[2] && nchar(sub("\\S.*$", "", lines[end + 1])) > indent &&
             grepl("^\\s", lines[end + 1]))
        end <- end + 1
      new <- strsplit(yaml::as.yaml(setNames(list(yaml_value(fields[[key]])), key)), "\n")[[1]]
      new <- paste0(strrep(" ", indent), new)
      lines <- c(lines[seq_len(start - 1)], new, lines[-seq_len(end)])
    } else {
      new <- strsplit(yaml::as.yaml(setNames(list(yaml_value(fields[[key]])), key)), "\n")[[1]]
      lines <- c(lines[seq_len(delim[2] - 1)], new, lines[delim[2]:length(lines)])
    }
    delim <- which(lines == "---")
  }

  writeLines(lines, file)
}

yaml_value <- function(x) {
  if (is.numeric(x) && length(x) == 1 && x == round(x)) as.integer(x) else x
}

# }}}

# use_presentation {{{

#' Create a new WMR presentation
#'
#' Drafts an R Markdown presentation from the package template, using the
#' `presentation()` output format.
#'
#' @param file Character. Path of the new `.Rmd` file, with or without the
#'   extension.
#' @param ... Named YAML front matter fields to set in the new file, e.g.
#'   `title = "My talk"`.
#'
#' @return Invisibly, the path of the created file.
#'
#' @examples
#' \dontrun{
#' use_presentation("example", title = "My talk", author = "Iago Mosqueira")
#' rmarkdown::render("example.Rmd")
#' }
#'
#' @seealso [presentation()]
#' @export
use_presentation <- function(file, ...) {
  use_wmr_template("presentation", file, create_dir = FALSE, ...)
}

# }}}

# use_working_document {{{

#' Create a new WMR working document
#'
#' Drafts an R Markdown working document from the package template, using the
#' `working_document()` output format.
#'
#' @param file Character. Path of the new `.Rmd` file, with or without the
#'   extension.
#' @param ... Named YAML front matter fields to set in the new file, e.g.
#'   `right_header = "C000/26"`.
#'
#' @return Invisibly, the path of the created file.
#'
#' @examples
#' \dontrun{
#' use_working_document("report", title = "Working document")
#' rmarkdown::render("report.Rmd")
#' }
#'
#' @seealso [working_document()]
#' @export
use_working_document <- function(file, ...) {
  use_wmr_template("working_document", file, create_dir = FALSE, ...)
}

# }}}

# use_wmreport {{{

#' Create a new WMR report (R Markdown)
#'
#' Drafts an R Markdown report in its own folder from the package template,
#' using the [wmreport()] output format.
#'
#' @param file Character. Name of the report, without extension. The report is
#'   created as `file/file.Rmd`.
#' @param ... Named YAML front matter fields to set in the new file, e.g.
#'   `report_number = "C000/26"`.
#'
#' @return Invisibly, the path of the created file.
#'
#' @examples
#' \dontrun{
#' use_wmreport("myreport", title = "My report", report_number = "C000/26")
#' rmarkdown::render("myreport/myreport.Rmd")
#' }
#'
#' @seealso [wmreport()], [use_wmreport_qmd()]
#' @export
use_wmreport <- function(file, ...) {
  use_wmr_template("wmreport", file, create_dir = FALSE, ...)
}

# }}}

# use_wmreport_qmd {{{

#' Create a new WMR report (Quarto)
#'
#' Writes a new Quarto (`.qmd`) report from the WMR report skeleton, ready to
#' be rendered to the WMR Word style with [wmr_render()].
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
#' use_wmreport_qmd("myreport", dir = "myreport")
#' wmr_render("myreport/myreport.qmd")
#' }
#'
#' @seealso [wmr_render()], [use_wmreport()]
#' @export
use_wmreport_qmd <- function(file = "report", dir = ".", overwrite = FALSE) {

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

# -- template_fields {{{

#' @title Template fields
#' @description Lists the YAML fields of a template, with their defaults.
#' @param template One of "wmreport", "presentation" or "working_document".
#' @return A named list.
template_fields <- function(template = c("wmreport", "presentation",
  "working_document")) {
  template <- match.arg(template)
  rmarkdown::yaml_front_matter(system.file("rmarkdown", "templates",
    template, "skeleton", "skeleton.Rmd", package = "wmrkdown",
    mustWork = TRUE))
}
# }}}
