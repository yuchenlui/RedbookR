
library(ggplot2)
library(ggpubr)
library(ggsignif)
library(tidyverse)
library(ggprism)
library(vioplot)
library(RColorBrewer)
library(grid)
library(scales)
df <- data.frame(
  A_1 = c(2,5,6,5,4,8,6,3,8,9),
  A_2 = c(5,8,6,3,4,7,9,3,6,4),
  B_1 = c(15,10,5,18,12,13,16,14,10,9),
  B_2 = c(25,20,23,15,14,24,20,22,25,26),
  C_1 = c(1,3,6,5,2,3,6,2,4,1),
  C_2 = c(7,8,9,6,7,8,9,6,7,10)
)
head(df)
df <- df %>%
  gather(key = 'samples',value = 'values')

df$group = rep(c("A","B","C"), each = 20)
head(df)

p1 <- ggplot(df, aes(x=samples, y=values, fill=samples)) +
  geom_violin()

p1

p2<-p1+geom_boxplot(alpha=1,outlier.size=0, size=0.3, width=0.2,fill="white")+
  stat_summary(fun="mean",geom="point",shape=21, size=2,fill="blue")
p2

col=c("#000000", "#be0027", "#cf8d2e","#e4e932","#2c9f45","#371777")
p3<-p2+scale_fill_manual(values = col)
p3

p4<-p3+facet_grid(~group,scales = 'free')
p4

p5<-p1+geom_signif(comparisons = list(c("A_1","A_2"),
                                      c("B_1","B_2"),
                                      c("C_1","C_2")),
                   map_signif_level = T,
                   test = t.test,
                   size=0.8,color="black")
p5

p <- ggplot(df, aes(x=samples, y=values, fill=group))+
  geom_violin(trim = T,position = position_dodge(width = 0.1), scale = 'width')+
  geom_boxplot(alpha=1,outlier.size=0, size=0.3, width=0.2,fill="white")+
  stat_summary(fun="mean",geom="point",shape=21, size=2,fill="blue")+
  labs(x="Samples",y=NULL)+
  theme_prism(palette = "flames",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_fill_prism(palette = "flames")+
  geom_signif(comparisons = list(c("A_1","A_2"),
                                 c("B_1","B_2"),
                                 c("C_1","C_2")),
              map_signif_level = T,
              test = "t.test",
              tip_length = c(c(0.01,0.01),
                             c(0.01,0.01),
                             c(0.01,0.01)),
              size=0.8,color="black")
p

color <- colorRampPalette(brewer.pal(11,"BrBG"))(30)
col <- colorRampPalette(brewer.pal(9,"Set1"))(6)
ggplot(df, aes(x=samples, y=values, fill=samples))+
  geom_violin(trim = T,position = position_dodge(width = 0.1), scale = 'width')+
  geom_boxplot(alpha=1,outlier.size=0, size=0.3, width=0.2,fill="white")+
  stat_summary(fun="mean",geom="point",shape=21, size=2,fill="blue")+
  labs(x=NULL,y=NULL)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.line=element_line(),
        legend.position="none",
        axis.text=element_text(color='#003b64',size=12),
        legend.text = element_text(color='#003b64',size=12),
        axis.title= element_text(size=12),
        axis.text.x=element_text(angle = 45,vjust = 1,hjust = 1))+
  scale_fill_manual(values = col)+
  geom_signif(comparisons = list(c("A_1","A_2"),
                                 c("B_1","B_2"),
                                 c("C_1","C_2")),
              map_signif_level = T,
              test = "t.test",
              tip_length = c(c(0.01,0.01),
                             c(0.01,0.01),
                             c(0.01,0.01)),
              size=0.8,color="black")

grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
