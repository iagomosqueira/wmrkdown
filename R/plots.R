# plots.R - ggplot functions for slide designs
# wmrkdown/R/plots.R

# Copyright (c) WMR, 2026.
# Author: Iago MOSQUEIRA <iago.mosqueira@wur.nl>
#
# Distributed under the terms of the EUPL-1.2


globalVariables(c(".pt", "colour", "label", "margin", "number",
  "text_colour", "x"))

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
