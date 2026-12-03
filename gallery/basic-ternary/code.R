library(ggplot2)
library(RColorBrewer)
library(grid)
library(scales)

df <- read.table(file = "data.txt", sep = "\t", header = TRUE, check.names = FALSE)
# Cycle the four groups across however many rows the table has.
df$group <- rep(c("T", "D", "L", "K"), length.out = nrow(df))
df$size <- apply(df[2:4], 1, mean)

# ---------------------------------------------------------------------------
# Ternary plot in base ggplot2: barycentric coordinates mapped onto an
# equilateral triangle, with constant-component grid lines and axis ticks.
# Input: three columns of proportions or counts that sum to a constant.
# ---------------------------------------------------------------------------

SQ3 <- sqrt(3) / 2          # height of a unit equilateral triangle
A_APEX <- c(0.5, SQ3)
B_CORNER <- c(0, 0)
C_CORNER <- c(1, 0)

# Rows summing to zero have no position on the triangle — drop them rather than
# divide by zero and plot NaN.
n0 <- nrow(df)
df <- df[rowSums(df[c("A", "B", "C")]) > 0, ]
if (nrow(df) < n0)
  message(sprintf("dropped %d row(s) with A + B + C = 0", n0 - nrow(df)))

tern_xy <- function(A, B, C) {
  s <- A + B + C
  data.frame(x = (C + 0.5 * A) / s, y = SQ3 * A / s)
}

# ---- constant-component grid lines ----------------------------------------
# A = k means B + C = 1 - k, i.e. the segment spanning (A=k, B=1-k, C=0) and
# (A=k, B=0, C=1-k). B and C follow by symmetry.
grid_lv <- c(0.2, 0.4, 0.6, 0.8)

grid_ab <- do.call(rbind, lapply(grid_lv, function(k) {
  p <- tern_xy(c(k, k), c(1 - k, 0), c(0, 1 - k))
  p$comp <- "A"; p$k <- k; p
}))
grid_bc <- do.call(rbind, lapply(grid_lv, function(k) {
  p <- tern_xy(c(1 - k, 0), c(k, k), c(0, 1 - k))
  p$comp <- "B"; p$k <- k; p
}))
grid_cc <- do.call(rbind, lapply(grid_lv, function(k) {
  p <- tern_xy(c(1 - k, 0), c(0, 1 - k), c(k, k))
  p$comp <- "C"; p$k <- k; p
}))
grid_df <- rbind(grid_ab, grid_bc, grid_cc)
grid_df$grp <- paste(grid_df$comp, grid_df$k)

# ---- axis ticks and numbers -----------------------------------------------
# Start at 0.2 so three zeros do not pile up on the two bottom corners.
brk <- seq(0.2, 1, by = 0.2)

# Ticks sit on the edge opposite their own component: A on the B-C edge, etc.
tick_A <- tern_xy(brk, 1 - brk, 0)                       # left edge, going up
tick_B <- tern_xy(0, brk, 1 - brk)                       # bottom edge
tick_C <- tern_xy(1 - brk, 0, brk)                       # right edge

# Outward normals, so labels sit outside the triangle.
off <- 0.055
tick_A$x <- tick_A$x - off * SQ3; tick_A$y <- tick_A$y + off * 0.5
tick_B$y <- tick_B$y - off * 1.15
tick_C$x <- tick_C$x + off * SQ3; tick_C$y <- tick_C$y + off * 0.5

tick_A$lab <- brk * 100; tick_B$lab <- brk * 100; tick_C$lab <- brk * 100

# ---- triangle border ------------------------------------------------------
border <- data.frame(x = c(A_APEX[1], B_CORNER[1], C_CORNER[1], A_APEX[1]),
                     y = c(A_APEX[2], B_CORNER[2], C_CORNER[2], A_APEX[2]))

# ---- points ---------------------------------------------------------------
pts <- tern_xy(df$A, df$B, df$C)
pts$group <- df$group
pts$size <- df$size

# Interpolating the 11-colour Set1 ramp yields blends; brewer.pal(4, "Set1")
# would give four distinct colours instead.
col <- colorRampPalette(brewer.pal(11, "Set1"))(4)
color <- colorRampPalette(brewer.pal(11, "PuOr"))(30)

p <- ggplot() +
  # PuOr gradient as a background raster, not a device-level wash.
  annotation_custom(rasterGrob(alpha(color, 0.1), interpolate = TRUE),
                    xmin = -Inf, xmax = Inf, ymin = -Inf, ymax = Inf) +
  geom_line(data = grid_df, aes(x, y, group = grp),
            colour = "grey88", linewidth = 0.3) +
  geom_path(data = border, aes(x, y), colour = "grey45", linewidth = 0.5) +
  geom_point(data = pts, aes(x, y, size = size, colour = group), alpha = 0.8) +
  geom_text(data = tick_A, aes(x, y, label = lab), size = 3, colour = "grey25") +
  geom_text(data = tick_B, aes(x, y, label = lab), size = 3, colour = "grey25") +
  geom_text(data = tick_C, aes(x, y, label = lab), size = 3, colour = "grey25") +
  annotate("text", x = 0.5 - 0.10, y = SQ3 * 0.62, label = "A",
           size = 4, colour = "grey20") +
  annotate("text", x = -0.075, y = -0.075, label = "B",
           size = 4, colour = "grey20") +
  annotate("text", x = 1.075, y = -0.075, label = "C",
           size = 4, colour = "grey20") +
  scale_colour_manual(values = col) +
  guides(colour = guide_legend(override.aes = list(size = 4))) +
  coord_fixed(xlim = c(-0.14, 1.14), ylim = c(-0.14, SQ3 + 0.06), clip = "off") +
  labs(title = "Ternary plot", x = NULL, y = NULL) +
  theme_void() +
  theme(plot.title = element_text(size = 15, hjust = 0.5))

p
