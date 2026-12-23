# plots.R - ggplot functions for slide designs
# wmrkdown/R/plots.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2


globalVariables(c("colour", "label", "number", "text_colour", "x"))

# functions {{{

# wrap_to: Wrap text to a box width
wrap_to <- function(x, width_in, pt) {
  n <- floor(width_in * 72 / (pt * 0.5))
  unname(mapply(function(s, k) paste(strwrap(s, k), collapse = "\n"), x, n))
}

# canvas: Wrap text to a box width given in inches
canvas <- function(width, height) {
  ggplot() +
    coord_cartesian(xlim = c(0, width), ylim = c(0, height), expand = FALSE) +
    theme_void() +
    theme(plot.margin = margin(0, 0, 0, 0))
}

# square_height: height for square layout from number of blocks and width

#' @title Height for square blocks
#' @description Computes the plot height that makes each block drawn by
#'   `block_plot()` square, given the plot width, the number of blocks and the
#'   gap between them.
#' @param blocks A list with one element per block. Only its length is used.
#' @param width Width of the plot in inches. Must match the width of the
#'   graphics device and the `width` used in `block_plot()`.
#' @param gap Gap between blocks in inches. Must match the `gap` used in
#'   `block_plot()`.
#' @return A single number: the height of the plot in inches.
#' @examples
#' blocks <- list(
#'   list(number = "3", text = "tested MPs"),
#'   list(number = "60%", text = "tuning target"),
#'   list(number = "1", text = "decision asked"))
#'
#' square_height(blocks)
#' square_height(blocks, width = 8)

square_height <- function(blocks, width = 5.5, gap = 0.12) {
  n <- length(blocks)
  (width - gap * (n - 1)) / n
}


callout_icons <- function() {
  c(
    "warning",
    "info-circle",
    "circle-check",
    "circle-x",
    "help-circle",
    "lightbulb",
    "target"
  )
}

.callout_icon_grob <- function(path) {

  ext <- tolower(tools::file_ext(path))

  if (ext == "png") {
    if (!requireNamespace("png", quietly = TRUE)) {
      stop("Install 'png' to use PNG icons.")
    }

    img <- png::readPNG(path)

  } else if (ext == "svg") {
    if (!requireNamespace("rsvg", quietly = TRUE)) {
      stop("Install 'rsvg' to use SVG icons.")
    }

    img <- rsvg::rsvg(path, width = 512, height = 512)

  } else {
    stop("Icon must be an SVG or PNG file.")
  }

  grid::rasterGrob(
    img,
    width = grid::unit(1, "npc"),
    height = grid::unit(1, "npc"),
    interpolate = TRUE
  )
}

get_callout_icon <- function(name) {

  if (!name %in% names(callout_icons)) {
    stop("Unknown callout icon: ", name)
  }

  path <- system.file(
    "icons",
    paste0(name, ".svg"),
    package = "yourpackage"
  )

  if (path == "") {
    stop("Icon file not found: ", name)
  }

  path
}



# }}}

# block_plot {{{

#' @title Block plot
#' @description Draws a horizontal sequence of blocks with a number and text.
#' @param blocks A list of lists, each containing `number`, `text`, and optionally `colour` and `text_colour`.
#' @param width Width of the plot in inches.
#' @param height Height of the plot in inches.
#' @param gap Gap between blocks in inches.
#' @param number_pt Font size for the number in points.
#' @param text_pt Font size for the text in points.
#' @examples
#' # 3 blocks with numbers and text, one with a different colour
#' blocks <- list(
#'   list(number = "3", text = "tested MPs shortlisted: MP2, MP4 and MP5"),
#'   list(number = "60%", text = "tuning target: probability of Kobe green in 2041–2050"),
#'   list(number = "1", text = "decision asked: consider one of the three for 
#'     implementation", colour = "#FF810A", text_colour = "black"))
#' # Plot blocks
#' block_plot(blocks)
#' \dontrun{
#' # Use square_height with same width to get a square layout
#' png("blocks.png", width = 5.5, height = square_height(blocks, width=5.5),
#'   units = "in", res = 300)
#' block_plot(blocks, width = 5.5, number_pt = 28, text_pt = 8)
#' dev.off()
#' \}

block_plot <- function(blocks, width = 10, height = 2.6,
  gap = 0.12, number_pt = 40, text_pt = 12) {

  # EXTRACT one field from every block, with a default if missing
  get <- function(name, default = NA) {
    vapply(blocks, function(b) {
      as.character(if (is.null(b[[name]])) default else b[[name]])
    }, character(1))
  }

  # SET positions
  n <- length(blocks)
  w <- (width - gap * (n - 1)) / n
  xmin <- (seq_len(n) - 1) * (w + gap)

  # CONVERT to data.frame, wrapping text and filling default colours
  d <- data.frame(number = get("number"), xmin = xmin, x = xmin + w / 2,
    label = wrap_to(get("text"), w - 0.2, text_pt),
    colour = get("colour", "#0C3A66"),
    text_colour = get("text_colour", "white"))

  # PLOT
  canvas(width, height) +
    geom_rect(data = d, aes(xmin = xmin, xmax = xmin + w, ymin = 0,
      ymax = height, fill = colour)) +
    geom_text(data = d, aes(x, height * 0.68, label = number,
      colour = text_colour), size = number_pt / .pt, fontface = "bold") +
    geom_text(data = d, aes(x, height * 0.44, label = label,
      colour = text_colour),
      size = text_pt / .pt, vjust = 1, lineheight = 1) +
    scale_fill_identity() +
    scale_colour_identity()
}

# }}}

# callout_plot {{{

#' @title Callout plot
#' @description Draws a box with a short heading and one message.
#' @param text The message, a single string.
#' @param heading Heading above the message.
#' @param width Width of the plot in inches. Must match the device width.
#' @param height Height of the plot in inches.
#' @param text_pt Font size for heading and text in points, defaults to 12.
#' @param heading_pt Font size for heading in points, defaults to 1.5 times `text_pt`.
#' @param accent Colour of the bar on the left.
#' @param icon Optional icon to display before the heading.
#' @return A ggplot object.
#' @examples
#' callout_plot("Adopt one of the three candidate procedures.")
#' # Change heading, accent colour and font size
#' callout_plot(heading="WARNING",
#'   "Adoption must not be delayed to avoid further problems with certification",
#'   accent="red", heading_pt=24)
#'  # Add an icon to heading
#'  callout_plot(heading="WARNING",
#'  "Adoption must not be delayed to avoid further problems with certification.",
#'  icon="!", accent="red", heading_pt=20)
#' \dontrun{
#' # Icons from emojifont ill render on pdf
#' library(emojifont)
#' callout_plot(heading="WARNING",
#'   "Adoption must not be delayed to avoid further problems with certification",
#'   icon=emoji("warning"), accent="red", heading_pt=20)

callout_plot <- function(text, heading = "Decision", width = 5.5,
  height = 1.1, text_pt = 12, heading_pt = text_pt * 1.5,
  accent = "#FF810A", icon = "") {

  body <- wrap_to(text, width - 0.5, text_pt)

  has_icon <- is.character(icon) && length(icon) == 1 &&
    !is.na(icon) && nzchar(icon)

  icon_x <- 0.3
  heading_x <- if (has_icon) 0.65 else 0.3
  icon_y <- height * 0.75

  p <- canvas(width, height) +
    annotate("rect", 
      xmin = 0, xmax = width,
      ymin = 0, ymax = height,
      fill = "#EAF1F8") +
    coord_fixed(ratio = 1) +
    annotate("rect",
      xmin = 0, xmax = 0.12,
      ymin = 0, ymax = height,
      fill = accent)

  if (has_icon) {

    # 1. User-provided SVG or PNG file
    is_file <- file.exists(icon) &&
      tolower(tools::file_ext(icon)) %in% c("svg", "png")

    # 2. Named icon supplied with the package
    is_builtin <- icon %in% callout_icons()

    if (is_file || is_builtin) {

      if (is_builtin) {
        icon_path <- system.file(
          "icons",
          paste0(icon, ".svg"),
          package = "wmrkdown"
        )

        if (icon_path == "") {
          stop("Bundled icon not found: ", icon)
        }
      } else {
        icon_path <- icon
      }

      grob <- .callout_icon_grob(icon_path)

      icon_size <- heading_pt / 72 * 1.2

      p <- p +
        annotation_custom(
          grob,
          xmin = icon_x,
          xmax = icon_x + icon_size,
          ymin = icon_y - icon_size / 2,
          ymax = icon_y + icon_size / 2
        )

    } else {

      # 3. Ordinary text character
      p <- p +
        annotate("text",
          x = icon_x,
          y = icon_y,
          label = icon,
          hjust = 0,
          colour = accent,
          size = heading_pt / .pt
        )
    }
  }

  p +
    annotate("text",
      x = heading_x,
      y = icon_y,
      label = heading,
      hjust = 0,
      fontface = "bold",
      colour = "black",
      size = heading_pt / .pt
    ) +
    annotate("text",
      x = 0.3,
      y = height * 0.38,
      label = body,
      hjust = 0,
      size = text_pt / .pt,
      lineheight = 0.95
    )
}
# }}}

