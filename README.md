
# wmrkdown

<!-- badges: start -->
[![License: EUPL 1.2](https://img.shields.io/badge/License-EUPL--1.2-blue.svg)](https://interoperable-europe.ec.europa.eu/collection/eupl/eupl-text-eupl-12)
[![name status badge](https://iagomosqueira.r-universe.dev/badges/:name)](https://iagomosqueira.r-universe.dev/)
[![wmrkdown status badge](https://iagomosqueira.r-universe.dev/wmrkdown/badges/version)](https://iagomosqueira.r-universe.dev/wmrkdown)
![GitHub issues](https://img.shields.io/github/issues/iagomosqueira/wmrkdown)
<!-- badges: end -->

The goal of wmrkdown is to provide `rmarkdown` and Quarto versions of WMR / WUR document templates.

| Template | Format | Output | Create with | Render with |
|---|---|---|---|---|
| Presentation | R Markdown | PDF (Beamer) | `use_presentation()` | `rmarkdown::render()` |
| WMR report | R Markdown | Word (docx) | `use_wmreport()` | `rmarkdown::render()` |
| WMR report | Quarto (qmd) | Word (docx) | `use_wmreport_qmd()` | `wmr_render()` |
| Working document | R Markdown | PDF | `use_working_document()` | `rmarkdown::render()` |

## Installation

You can install wmrkdown from [r-universe](https://iagomosqueira.r-universe.dev/wmrkdown) using:

``` r
install.packages("wmrkdown", repos=c("https://iagomosqueira.r-universe.dev",
  "https://cloud.r-project.org"))
```

The PDF templates need a LaTeX installation. If you do not have one, use the tinytex package:

```r
install.packages("tinytex")
tinytex::install_tinytex()
```

The Quarto report template needs the `quarto` R package:

```r
install.packages("quarto")
```

## Structure

The package provides:

- `presentation()`, a Beamer output format with WUR styling, used in the YAML of a presentation.
- `wmreport()`, a Word output format with the WMR reference document and Lua filter, used in the YAML of an R Markdown report.
- `working_document()`, a PDF output format with numbered sections and a custom header, useful for working groups. Not an official WMR template.
- `use_presentation()`, `use_working_document()` and `use_wmreport()`, which create an R Markdown file from a template. Named arguments set YAML fields in the new file.
- `use_wmreport_qmd()`, which creates a new Quarto report.
- `wmr_render()`, which renders a Quarto report to the WMR Word style.

Templates for `rmarkdown::draft()` live in `inst/rmarkdown/templates/`: `presentation`, `working_document` and `wmreport`.

## Examples

### Presentation

Create the presentation file `example.Rmd` in the current folder. Named arguments set YAML fields:

``` r
library(wmrkdown)

use_presentation("example", title = "My talk", author = "Name Surname")
```

Edit the file, then render it to PDF:

``` r
rmarkdown::render("example.Rmd")
```

The YAML uses the `presentation()` output format:

```yaml
output: wmrkdown::presentation
```

### Working document

Create the document `report.Rmd`. Named arguments set YAML fields, including the header fields under `output`:

``` r
use_working_document("report", title = "Working document", right_header = "C000/26")
```

Edit the file, then render it to PDF:

``` r
rmarkdown::render("report.Rmd")
```

The header fields are set under the `working_document()` output format:

```yaml
output:
  wmrkdown::working_document:
    left_header: "WMR working document"
    right_header: "2026"
```

### WMR report (R Markdown)

Create the report in its own folder. This creates `myreport/myreport.Rmd`, with named arguments setting YAML fields:

``` r
use_wmreport("myreport", title = "My report", report_number = "C000/26")
```

Fill in the other cover fields in the YAML (`reviewer_name`, ...) and render it to Word:

``` r
rmarkdown::render("myreport/myreport.Rmd")
```

The YAML uses the `wmreport()` output format:

```yaml
output: wmrkdown::wmreport
```

### WMR report (Quarto)

Create the Quarto report `myreport/myreport.qmd`:

``` r
library(wmrkdown)

use_wmreport_qmd("myreport", dir = "myreport")
```

Edit the cover fields in the YAML, then render it to Word with the WMR reference document and filter:

``` r
wmr_render("myreport/myreport.qmd")
```

`wmr_render()` is a wrapper around `quarto::quarto_render()`. You can call Quarto directly with the same WMR reference document and Lua filter, from R or from the terminal.

From R:

``` r
quarto::quarto_render("myreport/myreport.qmd", output_format = "docx",
  metadata = list(format = list(docx = list(
    "reference-doc" = system.file("wmr", "reference.docx", package = "wmrkdown"),
    filters = list(system.file("wmr", "wmr.lua", package = "wmrkdown"))))))
```

From the terminal with the Quarto CLI, first create `wmr.yml` with the paths to the reference document and filter:

```yaml
format:
  docx:
    reference-doc: /path/to/wmrkdown/wmr/reference.docx
    filters:
      - /path/to/wmrkdown/wmr/wmr.lua
```

Replace `/path/to/wmrkdown` with the installed package folder (`system.file(package = "wmrkdown")` in R), then render:

```sh
quarto render myreport/myreport.qmd --to docx --metadata-file wmr.yml
```

Both report types have the same cover fields and the same skeleton body: an introduction, a methods section and a figure with a caption.

Fields left empty in the YAML (for example `bas_code: ""` or `reviewer_date: ""`) are not printed on the cover, colophon or justification.

Level-1 headings starting with `Annex` (for example `# Annex 1 Individual sensitivity scores`) are placed after the Justification, each on a new page. Annex headings are unnumbered, as the Summary and Justification headings are.

To add a digital cover page before the title page, set `cover_image` to an image path relative to the document (for example `cover_image: "cover.png"`). The image is placed at the top of its own page, 16.5 cm wide, followed by the title, subtitle and authors.

Each function has its own help page, for example `?use_wmreport_qmd` or `?wmr_render`.
