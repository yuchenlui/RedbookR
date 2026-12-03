
library(ggplot2)
library(dplyr)

df <- read.table("iris.txt", header = 1, check.names = F, sep = "\t")

p <- ggplot(iris,aes(Sepal.Length,Sepal.Width))+
  geom_point(aes(color=Species))+
  theme_bw()
p

p1 <- p+stat_ellipse(aes(fill=Species,color=Species),
                     geom = "polygon",
                     level = 0.95,
                     linetype=1,linewidth=0.6,alpha=0.2)
p1

mean <- aggregate(df[,1:2], by=list(df$Species), mean)
colnames(mean)[1] <- "Species"
df1 <- merge(df, mean, by = 'Species')
df1
p2 <- p1+geom_segment(data = df1, aes(x = Sepal.Length.y, y = Sepal.Width.y,
                                      xend = Sepal.Length.x, yend = Sepal.Width.x, color = Species),
                      alpha = 0.6, show.legend = FALSE)
p2

plot1 <- ggplot(iris,aes(Sepal.Length,Sepal.Width))+
  geom_point(aes(fill = Species),
             size = 3, shape = 21, color = "black")+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(color = "black", size = 12))+
  scale_fill_manual(values = c("#46bc99","#f68d42","#5ec6f2"))

plot2 <- ggplot(iris,aes(Sepal.Length,Sepal.Width))+
  geom_segment(data = df1, aes(x = Sepal.Length.y, y = Sepal.Width.y,
                               xend = Sepal.Length.x, yend = Sepal.Width.x,
                               color = Species),
               alpha = 0.8, linewidth = 1, show.legend = FALSE)+
  geom_point(aes(fill = Species),
             size = 3, shape = 21, color = "black")+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(color = "black", size = 12))+
  scale_color_manual(values = c("#46bc99","#f68d42","#5ec6f2"))+
  scale_fill_manual(values = c("#46bc99","#f68d42","#5ec6f2"))

plot3 <- ggplot(iris,aes(Sepal.Length,Sepal.Width))+
  geom_point(aes(fill = Species),
             size = 3, shape = 21, color = "black")+
  stat_ellipse(aes(fill=Species,color=Species),
               geom = "polygon",
               level = 0.95,
               linetype=1,linewidth=0.6,alpha=0.2)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(color = "black", size = 12))+
  scale_color_manual(values = c("#46bc99","#f68d42","#5ec6f2"))+
  scale_fill_manual(values = c("#46bc99","#f68d42","#5ec6f2"))

plot4 <- ggplot(iris,aes(Sepal.Length,Sepal.Width))+
  geom_segment(data = df1, aes(x = Sepal.Length.y, y = Sepal.Width.y,
                               xend = Sepal.Length.x, yend = Sepal.Width.x,
                               color = Species),
               alpha = 0.8, linewidth = 1, show.legend = FALSE)+
  geom_point(aes(fill = Species),
             size = 3, shape = 21, color = "black")+
  stat_ellipse(aes(fill=Species,color=Species),
               geom = "polygon",
               level = 0.95,
               linetype=1,linewidth=0.6,alpha=0.2)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(color = "black", size = 12))+
  scale_color_manual(values = c("#46bc99","#f68d42","#5ec6f2"))+
  scale_fill_manual(values = c("#46bc99","#f68d42","#5ec6f2"))

library(patchwork)
(plot1+plot2)/(plot3+plot4)
