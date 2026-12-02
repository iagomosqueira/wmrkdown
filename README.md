
# wmrkdown

<!-- badges: start -->
<!-- badges: end -->

The goal of wmrkdown is to provide `rmarkdown` and Quarto versions of WMR document templates. Three templates are provided:

| Template | Format | Output | Create with | Render with |
|---|---|---|---|---|
| Presentation | R Markdown | PDF (Beamer) | `rmarkdown::draft()`, `template = "presentation"` | `rmarkdown::render()` |
| Working document | R Markdown | PDF | `rmarkdown::draft()`, `template = "working_document"` | `rmarkdown::render()` |
| WMR report | R Markdown | Word (docx) | `rmarkdown::draft()`, `template = "wmreport"` | `rmarkdown::render()` |
| WMR report | Quarto (qmd) | Word (docx) | `qmd_wmreport()` | `wmr_render()` |

## Installation

You can install wmrkdown from [github](https://github.com/iagomosqueira/wmrkdown) with:

``` r
devtools::install_git("https://github.com/iagomosqueira/wmrkdown")
```

Make sure the required dependencies are available in your system:

``` r
install.packages(c("rmarkdown", "knitr", "bookdown"))
```

The PDF templates need a LaTeX installation. If you do not have one, use the tinytex package:

```r
install.packages("tinytex")
tinytex::install_tinytex()
```

The Quarto report needs the `quarto` R package and the Quarto CLI:

```r
install.packages("quarto")
```

## Structure

The package provides:

- `presentation()`, a Beamer output format with WUR styling, used in the YAML of a presentation.
- `working_document()`, a PDF output format with numbered sections and a custom header.
- `wmreport()`, a Word output format with the WMR reference document and Lua filter, used in the YAML of an R Markdown report.
- `qmd_wmreport()`, which creates a new Quarto report.
- `wmr_render()`, which renders a Quarto report to the WMR Word style.

Templates for `rmarkdown::draft()` live in `inst/rmarkdown/templates/`: `presentation`, `working_document` and `wmreport`.

## Examples

### Presentation

Create the presentation file `example.Rmd` in the current folder:

``` r
library(wmrkdown)

rmarkdown::draft("example.Rmd",
  template = "presentation", package = "wmrkdown", edit = FALSE)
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

Create the document `report.Rmd`:

``` r
rmarkdown::draft("report.Rmd",
  template = "working_document", package = "wmrkdown", edit = FALSE)
```

Set the page headers in the YAML and render it to PDF:

``` r
rmarkdown::render("report.Rmd")
```

```yaml
output:
  wmrkdown::working_document:
    left_header: "WMR working document"
    right_header: "2026"
```

### WMR report (R Markdown)

Create the report in its own folder. This creates `myreport/myreport.Rmd`:

``` r
rmarkdown::draft("myreport",
  template = "wmreport", package = "wmrkdown", create_dir = TRUE, edit = FALSE)
```

Fill in the cover fields in the YAML (`title`, `report_number`, `reviewer_name`, ...) and render it to Word:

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

qmd_wmreport("myreport", dir = "myreport")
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

Each function has its own help page, for example `?qmd_wmreport` or `?wmr_render`.
