# tabler.R - DESC
# ~/Projects/WMR/wmrkdown/wmrkdown/inst/icons/tabler.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2

# Download bundled Tabler icons
# Run from the root of your R package

callout_icons <- c(
  warning     = "alert-triangle",
  information = "info-circle",
  success     = "circle-check",
  error       = "circle-x",
  question    = "help-circle",
  idea        = "bulb",
  decision    = "target"
)

# Pinned Tabler version
tabler_version <- "3.59.0"

base_url <- paste0(
  "https://cdn.jsdelivr.net/npm/@tabler/icons@",
  tabler_version,
  "/icons/outline/"
)

# Download each icon
for (icon_name in names(callout_icons)) {

  source_name <- unname(callout_icons[icon_name])

  source_url <- paste0(base_url, source_name, ".svg")

  destination <- file.path(
    paste0(icon_name, ".svg")
  )

  message("Downloading: ", icon_name, " <- ", source_name)

  status <- tryCatch(
    utils::download.file(
      source_url,
      destination,
      mode = "wb",
      quiet = TRUE
    ),
    error = function(e) 1L
  )

  if (status != 0L || !file.exists(destination)) {
    stop("Could not download icon: ", source_name)
  }

  # Basic validation: check that the downloaded file is SVG
  contents <- readLines(destination, warn = FALSE, n = 5)

  if (!any(grepl("<svg", contents, fixed = TRUE))) {
    unlink(destination)
    stop("Downloaded file is not a valid SVG: ", source_name)
  }
}

# Download Tabler licence
license_url <- paste0(
  "https://raw.githubusercontent.com/tabler/tabler-icons/v",
  tabler_version,
  "/LICENSE"
)

license_file <- file.path(
  "../",
  "LICENSE-THIRD-PARTY-TABLER"
)

license_status <- tryCatch(
  utils::download.file(
    license_url,
    license_file,
    mode = "wb",
    quiet = TRUE
  ),
  error = function(e) 1L
)

if (license_status != 0L) {
  warning("Please obtain and include the Tabler MIT licence manually.")
}

message("Icon download complete.")
