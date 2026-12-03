
library(circlize)

data <- read.table("data.txt",sep="\t",header = T,row.names = 1,check.names = F)
data <- as.matrix(data)
df <- data.frame(from = rep(rownames(data), ncol(data)),
                 to = rep(colnames(data), each = nrow(data)),
                 value = as.vector(data))

color <- NULL
color[c("A","B","C","D","E")] <- c("blue","red","yellow","green","pink")
color[rownames(data)] <- c("#40A4D8","#33BEB7","#B2C224","#FECC2F","#FBA127",
                           "#F66320","#DB3937","#A463D7","#0C5BCE","grey","black")
chordDiagram(df,
             grid.col =color,
             grid.border=NULL,
             transparency = 0.2,
             link.lwd = 0.01,
             link.lty = 1,
             link.border = 0,
             directional = -1,
             diffHeight = mm_h(2),
             direction.type = c("diffHeight","arrows"),
             link.arr.type = "big.arrow")

circos.clear()

legend("right",pch=20,legend=rownames(data),
       col=color[rownames(data)],bty="n",
       cex=1,pt.cex=3,border="black")

pdf(file="plot.pdf", width=9, height=5, pointsize=8)
chordDiagram(df,
             grid.col =color,
             grid.border=NULL,
             transparency = 0.2,
             link.lwd = 0.01,
             link.lty = 1,
             link.border = 0,
             directional = -1,
             diffHeight = mm_h(2),
             direction.type = c("diffHeight","arrows"),
             link.arr.type = "big.arrow")
legend("right",pch=20,legend=rownames(data),
       col=color[rownames(data)],bty="n",
       cex=1,pt.cex=3,border="black")
dev.off()
