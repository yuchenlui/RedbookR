
library(circlize)
library(ComplexHeatmap)

df <- read.table(file="example.txt",sep="\t",header=T,check.names=FALSE,row.names = 1)
Heatmap(df)
color <- colorRamp2(c(-5, 0, 5), c("blue", "white", "green"))
circos.par(gap.after = c(20))
circos.heatmap(df,
               col = color,
               dend.side = "inside",
               rownames.side = "outside",
               track.height = 0.4
               )
circos.track(track.index = get.current.track.index(), panel.fun = function(x, y) {
  if(CELL_META$sector.numeric.index == 1) {
    A = length(colnames(df))
    circos.text(rep(CELL_META$cell.xlim[2], A) + convert_x(0.2, "mm"),
                28+(1:A)*10,
                colnames(df),
                cex = 0.5, adj = c(0, 1), facing = "inside")
  }
}, bg.border = NA)
grid.draw(Legend(title = "Title", col_fun = color))

circos.clear()

color2=colorRamp2(c(-5, 0, 5), c("green", "white", "red"))
circos.heatmap(df,  col = color, dend.side = "outside")
circos.heatmap(df, col = color2,rownames.side = "inside")

circos.clear()
