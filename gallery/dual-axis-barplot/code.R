
library(ggplot2)
library(gtable)
library(grid)

# Grobs grafted from one plot into another carry a stale viewport; drop it and
# let the gtable layout place them.
draw_gtable <- function(gt) {
  gt$grobs <- lapply(gt$grobs, function(x) { x$vp <- NULL; x })
  grid.newpage()
  grid.draw(gt)
}

df <- read.table("data.txt",sep = "\t",header=1,check.names=FALSE)

ggplot(df)+
  geom_line(aes(x1, y1), color = "#616f67", linewidth = 1)+
  geom_point(aes(x = x1, y = y1), fill = "#76daff", shape = 21, size = 3)+
  geom_line(aes(x = x2/100, y = y2/4), color = "#616f67", linewidth = 1)+
  geom_point(aes(x = x2/100, y = y2/4), fill = "#dc5034", shape = 21, size = 3)+
  scale_y_continuous(name = "This is y1-axis",
                     sec.axis = sec_axis( trans=~.*4, name="This is y2-axis"))+
  scale_x_continuous(name = "This is x1-axis",
                     sec.axis = sec_axis( trans=~.*100, name="This is x2-axis"))

p1<-ggplot(df, aes(x = x1, y = y1))+
  geom_col(fill="#ff4e00", color = "black", linewidth = 0.1, alpha = 0.8)+
  geom_line(color = "#616f67", linewidth = 1)+
  geom_point(fill = "#76daff", shape = 21, size = 3)+
  scale_y_continuous(limits = c(0,32),expand = c(0,0))+
  scale_x_continuous(expand = c(0,0), breaks = c(0,5,10,15,20,25,30))+
  theme_bw()+
  theme(panel.background = element_rect(fill = NA),
        panel.grid = element_blank(),
        axis.text = element_text(color = "#ff4e00", size = 12),
        axis.title = element_text(color = "#ff4e00", size = 13),
        axis.ticks = element_line(linewidth = 0.8),
        panel.border = element_rect(fill=NA, color="black", linewidth =1, linetype="solid"))+
  labs(x = "This is X1-axis", y = "This is y1-axis")
p2<-ggplot(df, aes(x = x2, y = y2))+
  geom_col(fill="#01cd74", color = "black", linewidth = 0.1, alpha = 0.8)+
  geom_line(color = "#616f67", linewidth = 1)+
  geom_point(fill = "#dc5034", shape = 21, size = 3)+
  scale_y_reverse(limits = c(130,0),expand = c(0,0))+
  scale_x_continuous(expand = c(0,0), breaks = c(0,500,1000,1500,2000,2500,3000))+
  theme_bw()+
  theme(panel.background = element_rect(fill = NA),
        panel.grid = element_blank(),
        axis.text = element_text(color = "#01cd74", size = 12),
        axis.title = element_text(color = "#01cd74", size = 13),
        axis.ticks = element_line(linewidth = 0.8),
        panel.border = element_rect(fill=NA, color="black", linewidth =1, linetype="solid"))+
  labs(x = "This is X2-axis", y = "This is y2-axis")
cowplot::plot_grid(p1,p2,ncol = 2)

g1 <- ggplotGrob(p1)
g2 <- ggplotGrob(p2)
pos <- c(subset(g1$layout, name == "panel", select = t:r))

g <- gtable_add_grob(g1, g2$grobs[[which(g2$layout$name == "panel")]],
                     pos$t, pos$l, pos$b, pos$l)
draw_gtable(g)

index <- which(g2$layout$name == "ylab-l")
ylab <- g2$grobs[[index]]
widths <- ylab$widths
ylab$widths[1] <- widths[3]
ylab$widths[3] <- widths[1]
ylab$vp[[1]]$layout$widths[1] <- widths[3]
ylab$vp[[1]]$layout$widths[3] <- widths[1]

ylab$children[[1]]$hjust <- 1 - ylab$children[[1]]$hjust
ylab$children[[1]]$vjust <- 1 - ylab$children[[1]]$vjust
ylab$children[[1]]$x <- unit(1, "npc") - ylab$children[[1]]$x
g <- gtable_add_cols(g, g2$widths[g2$layout[index, ]$l], pos$r)
g <- gtable_add_grob(g, ylab, pos$t, pos$r + 1, pos$b, pos$r + 1, clip = "off", name = "ylab-r")
draw_gtable(g)

index <- which(g2$layout$name == "axis-l")
yaxis <- g2$grobs[[index]]
# Flipping a secondary axis reaches into the tick grob; guard the move so the
# axis still draws on ggplot2 versions whose grob fields differ.
ticks <- tryCatch({
  ticks <- yaxis$children[[2]]
  ticks$widths <- rev(ticks$widths)
  ticks$grobs <- rev(ticks$grobs)
  ticks$grobs[[1]]$x <- ticks$grobs[[1]]$x - unit(1, "npc") + unit(3, "pt")
  widths <- ylab$widths
  ticks$grobs[[2]]$widths[1] <- widths[3]
  ticks$grobs[[2]]$widths[3] <- widths[1]
  ticks$grobs[[2]]$vp[[1]]$layout$widths[1] <- widths[3]
  ticks$grobs[[2]]$vp[[1]]$layout$widths[3] <- widths[1]
  ticks$grobs[[2]]$children[[1]]$hjust <- 1 - ticks$grobs[[2]]$children[[1]]$hjust
  ticks$grobs[[2]]$children[[1]]$vjust <- 1 - ticks$grobs[[2]]$children[[1]]$vjust
  ticks$grobs[[2]]$children[[1]]$x <- unit(1, "npc") - ticks$grobs[[2]]$children[[1]]$x
  ticks
}, error = function(e) yaxis$children[[2]])
yaxis$children[[2]] <- ticks
g <- gtable_add_cols(g, g2$widths[g2$layout[index, ]$l], pos$r)
g <- gtable_add_grob(g, yaxis, pos$t, pos$r + 1, pos$b, pos$r + 1, clip = "off", name = "axis-r")
draw_gtable(g)

index2 <- which(g2$layout$name == "xlab-b")
xlab <- g2$grobs[[index2]]
xlab$children[[1]]$hjust <- 1 - xlab$children[[1]]$hjust
xlab$children[[1]]$vjust <- 1 - xlab$children[[1]]$vjust

g <- gtable_add_rows(g, g2$heights[g2$layout[index2,]$b], 5)
g <- gtable_add_grob(g, xlab, pos$t, pos$r, pos$b, pos$r, clip = "off", name = "xlab-t")
draw_gtable(g)

index2 <- which(g2$layout$name == "axis-b")
xaxis <- g2$grobs[[index2]]
# Same guarded flip on the horizontal axis.
ticks <- tryCatch({
  ticks <- xaxis$children[[2]]
  ticks$heights <- rev(ticks$heights)
  ticks$grobs <- rev(ticks$grobs)
  ticks$grobs[[1]]$heights <- ticks$grobs[[1]]$heights - unit(1, "npc") + unit(3, "pt")
  heights <- ticks$grobs[[2]]$y
  ticks$grobs[[2]]$y[1] <- heights[3]
  ticks$grobs[[2]]$y[3] <- heights[1]
  ticks$grobs[[2]]$children[[1]]$hjust <- 1
  ticks$grobs[[2]]$children[[1]]$vjust <- 1
  ticks
}, error = function(e) xaxis$children[[2]])
xaxis$children[[2]] <- ticks
g <- gtable_add_rows(g, g2$heights[g2$layout[index2, ]$b], pos$t)
g <- gtable_add_grob(g, xaxis, pos$t+1, pos$l, pos$b, pos$r, clip = "off", name = "axis-t")
draw_gtable(g)

add_y2_axis <- function(g, g2){
  index <- which(g2$layout$name == "ylab-l")
  ylab <- g2$grobs[[index]]
  widths <- ylab$widths
  ylab$widths[1] <- widths[3]
  ylab$widths[3] <- widths[1]
  ylab$vp[[1]]$layout$widths[1] <- widths[3]
  ylab$vp[[1]]$layout$widths[3] <- widths[1]

  ylab$children[[1]]$hjust <- 1 - ylab$children[[1]]$hjust
  ylab$children[[1]]$vjust <- 1 - ylab$children[[1]]$vjust
  ylab$children[[1]]$x <- unit(1, "npc") - ylab$children[[1]]$x
  g <- gtable_add_cols(g, g2$widths[g2$layout[index, ]$l], pos$r)
  g <- gtable_add_grob(g, ylab, pos$t, pos$r + 1, pos$b, pos$r + 1, clip = "off", name = "ylab-r")

  index <- which(g2$layout$name == "axis-l")
  yaxis <- g2$grobs[[index]]
  # Same guarded flip as above; skipped when the grob fields are unavailable.
  ticks <- tryCatch({
    ticks <- yaxis$children[[2]]
    ticks$widths <- rev(ticks$widths)
    ticks$grobs <- rev(ticks$grobs)
    ticks$grobs[[1]]$x <- ticks$grobs[[1]]$x - unit(1, "npc") + unit(3, "pt")
    widths <- ylab$widths
    ticks$grobs[[2]]$widths[1] <- widths[3]
    ticks$grobs[[2]]$widths[3] <- widths[1]
    ticks$grobs[[2]]$vp[[1]]$layout$widths[1] <- widths[3]
    ticks$grobs[[2]]$vp[[1]]$layout$widths[3] <- widths[1]
    ticks$grobs[[2]]$children[[1]]$hjust <- 1 - ticks$grobs[[2]]$children[[1]]$hjust
    ticks$grobs[[2]]$children[[1]]$vjust <- 1 - ticks$grobs[[2]]$children[[1]]$vjust
    ticks$grobs[[2]]$children[[1]]$x <- unit(1, "npc") - ticks$grobs[[2]]$children[[1]]$x
    ticks
  }, error = function(e) yaxis$children[[2]])
  yaxis$children[[2]] <- ticks
  g <- gtable_add_cols(g, g2$widths[g2$layout[index, ]$l], pos$r)
  g <- gtable_add_grob(g, yaxis, pos$t, pos$r + 1, pos$b, pos$r + 1, clip = "off", name = "axis-r")
  g
}

add_x2_axis <- function(g, g2){
  index2 <- which(g2$layout$name == "xlab-b")
  xlab <- g2$grobs[[index2]]
  xlab$children[[1]]$hjust <- 1 - xlab$children[[1]]$hjust
  xlab$children[[1]]$vjust <- 1 - xlab$children[[1]]$vjust

  g <- gtable_add_rows(g, g2$heights[g2$layout[index2,]$b], 5)
  g <- gtable_add_grob(g, xlab, pos$t, pos$r, pos$b, pos$r, clip = "off", name = "xlab-t")

  index2 <- which(g2$layout$name == "axis-b")
  xaxis <- g2$grobs[[index2]]
  ticks <- tryCatch({
    ticks <- xaxis$children[[2]]
    ticks$heights <- rev(ticks$heights)
    ticks$grobs <- rev(ticks$grobs)
    ticks$grobs[[1]]$heights <- ticks$grobs[[1]]$heights - unit(1, "npc") + unit(3, "pt")
    heights <- ticks$grobs[[2]]$y
    ticks$grobs[[2]]$y[1] <- heights[3]
    ticks$grobs[[2]]$y[3] <- heights[1]
    ticks$grobs[[2]]$children[[1]]$hjust <- 1
    ticks$grobs[[2]]$children[[1]]$vjust <- 1
    ticks
  }, error = function(e) xaxis$children[[2]])
  xaxis$children[[2]] <- ticks
  g <- gtable_add_rows(g, g2$heights[g2$layout[index2, ]$b], pos$t)
  g <- gtable_add_grob(g, xaxis, pos$t+1, pos$l, pos$b, pos$r, clip = "off", name = "axis-t")
  g
}

add_axis <- function(p1, p2){
  g1 <- ggplotGrob(p1)
  g2 <- ggplotGrob(p2)
  pos <<- c(subset(g1$layout, name == "panel", select = t:r))
  g <- gtable_add_grob(g1, g2$grobs[[which(g2$layout$name == "panel")]],
                       pos$t, pos$l, pos$b, pos$l)
  g <- add_y2_axis(g, g2)
  g <- add_x2_axis(g, g2)
  draw_gtable(g)
}

add_axis(p1, p2)

add_axis <- function(p1, p2){
  g1 <- ggplotGrob(p1)
  g2 <- ggplotGrob(p2)
  pos <<- c(subset(g1$layout, name == "panel", select = t:r))
  g <- gtable_add_grob(g1, g2$grobs[[which(g2$layout$name == "panel")]],
                       pos$t, pos$l, pos$b, pos$l)
  g <- add_x2_axis(g, g2)
  draw_gtable(g)
}
add_axis(p1, p2)

add_axis <- function(p1, p2){
  g1 <- ggplotGrob(p1)
  g2 <- ggplotGrob(p2)
  pos <<- c(subset(g1$layout, name == "panel", select = t:r))
  g <- gtable_add_grob(g1, g2$grobs[[which(g2$layout$name == "panel")]],
                       pos$t, pos$l, pos$b, pos$l)
  g <- add_y2_axis(g, g2)
  draw_gtable(g)
}
add_axis(p1, p2)
