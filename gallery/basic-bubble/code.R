
library(ggplot2)
library(ggprism)
library(RColorBrewer)
library(grid)
library(scales)
df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)

p1<-ggplot(df,aes(A,B,fill=C))+
  geom_point(aes(size=D,color=C))
p1

col<-c("#000000", "#be0027", "#cf8d2e","#e4e932","#2c9f45")
p2<-p1+scale_color_manual(values=col)
p2

p3<-p2+scale_size_continuous(range = c(0.5, 15))
p3

p4<-ggplot(df,aes(C,B,fill=A))+
  geom_point(aes(size=D,color=A))+
  scale_size_continuous(range = c(0.5, 15))
p4

p5<-ggplot(df,aes(A,B,color=C,size=D,fill=C))+
  geom_point(color="black",shape=22)
p5

ggplot(df,aes(A,B,
              color=C,
              size=D,
              fill=C))+
  geom_point(color="black",
             shape=21)+
  scale_size_continuous(range = c(0.5, 15))+
  theme_prism(palette = "flames",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_fill_prism(palette = "candy_bright")+
  labs(title = "Chart",
       subtitle = "XXXXXXX",
       x = "XXXXX",
       y = "XXXXX")

ggplot(df,aes(A,B,color=C,size=D,fill=C))+
  geom_point(color="black",
             shape=21,alpha=0.9)+
  scale_size_continuous(range = c(1, 15))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.line=element_line(),
        axis.text=element_text(color='black',size=12),
        legend.text = element_text(color='black',size=12),
        axis.title= element_text(size=12),
        axis.text.x=element_text(vjust = 1,hjust = 1),
        legend.key = element_blank())+
  scale_fill_manual(values=c("#34a186","#f9cb45","#b5182b","#4cb1c4","#ab96d2"))+
  labs(x = NULL,
       y = NULL)

color <- colorRampPalette(brewer.pal(11,"BrBG"))(30)
grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
