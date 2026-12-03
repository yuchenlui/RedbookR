
set.seed(12)
df <- data.frame(
  group=LETTERS[1:5],
  V1=sample(1:50, 5, replace = FALSE),
  V2=sample(20:50, 5, replace = FALSE),
  V3=sample(1:50, 5, replace = FALSE),
  V4=sample(30:50, 5, replace = FALSE),
  V5=sample(10:50, 5, replace = FALSE))
rownames(df)<-df$group
df<-df[-1]
df <- rbind(rep(50,5) , rep(0,5) , df)

library(fmsb)
library(RColorBrewer)
library(grid)
library(scales)
color <- colorRampPalette(brewer.pal(11,"PuOr"))(30)
radarchart(df,
           pcol=rainbow(5),
           plwd=2,
           plty=2,
           cglcol='grey',
           cglty=1,
           axistype=1,
           axislabcol='red',
           caxislabels=seq(0,50,5),
           cglwd=0.8,
           vlcex=0.8)
legend(x=1.2, y=1.2, legend = rownames(df[-c(1,2),]),
       bty = "n", pch=20 , col=rainbow(5) ,
       text.col = "black", cex=1.2, pt.cex=3)
grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)

col<- rainbow(5)
colors_in <- alpha(col,0.1)
radarchart(df,
           pcol=rainbow(5),
           pfcol=colors_in,
           plwd=1.5,
           plty=2,
           cglcol='grey70',
           cglty=1,
           axistype=1,
           axislabcol='red',
           caxislabels=seq(0,50,5),
           cglwd=0.8,
           vlcex=0.8)
legend(x=1.2, y=1.2, legend = rownames(df[-c(1,2),]),
       bty = "n", pch=20 , col=rainbow(5) ,
       text.col = "black", cex=1.2, pt.cex=3)

grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
