# examples.R - DESC
# wmrkdown/resources/examples/examples.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2


library(wmrkdown)


# -- WUR presentation {{{ ----

unlink("presentation.Rmd")

rmd <- use_presentation("presentation.Rmd",
  title = "WUR presentation template from Rmd",
  subtitle="Created using the wmrkdown package",
  author="Iago Mosqueira",
  email="iago.mosqueira@wur.nl",
  institute="Wageningen Marine Research")

# RENDER
rmarkdown::render(rmd)

# }}}

# -- WMR report from Rmd {{{ ----

unlink("report.Rmd")

str(template_fields("wmreport"))

use_wmreport("report.Rmd",
  title = "Definition of suitable areas for the implementation of the pre-
agreed rule",
  subtitle = "Final project report",
  author = list(list(name = "Name Surname (WMR)")),
  report_number = "C000/26",
  place = "IJmuiden",
  client = "Client name",
  project_number = "00000000",
  reviewer_name = "Name Surname")

# RENDER
rmarkdown::render("report.Rmd")

# }}}

# -- Working document Rmd {{{ ----

unlink("working_document.*")

str(template_fields("working_document"))

use_working_document("working_document.Rmd",
  title = "Definition of suitable areas for the implementation of the pre-
agreed rule",
  subtitle = "ICES WKSomething",
  date = "01-99 Month 2026",
  author = list(list(name = "Name Surname (WMR)")),
  institute = "Wageningen Marine Research",
  right_header = "Surname, Name (WMR)",
  left_header = "ICES WKSomething",
  bibliography = "references.bib")

# RENDER
rmarkdown::render("working_document.Rmd")

# }}}


