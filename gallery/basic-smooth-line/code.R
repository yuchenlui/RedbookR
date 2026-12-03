
library(ggplot2)
library(ggalt)
library(RColorBrewer)
library(grid)
library(scales)
data <- read.delim("data.txt",
                       header=T,
                       row.names=1,
                       sep="\t",
                       stringsAsFactors = FALSE,
                       check.names = FALSE)

data
data$Genus<-factor(
  data$Genus,
  levels=c("Bacillus","Cronobacter",
           "Enterobacterales",
           "Klebsiella","Pantoea",
           "Pseudomonas","Rosenbergiella"),
  labels = c("Bacillus","Cronobacter",
             "Enterobacterales",
             "Klebsiella","Pantoea",
             "Pseudomonas","Rosenbergiella"))

data
col <- c("#85BA8F", "#A3C8DC",
              "#349839","#EA5D2D",
              "black","#F09594","#2072A8")
color <- colorRampPalette(brewer.pal(11,"PuOr"))(30)
p=ggplot(data=data,
         aes(x=Compartment,y=RA,
             group=Genus,color=Genus))+
  geom_point(size=2.5)+
  labs(x="Compartments", y="Relative abundance (%)")+
  geom_line()+
  scale_x_discrete(limits=c("RS","RE","VE","SE","LE","P","BS"))+
  scale_colour_manual(values=col)+
  theme_bw() +
  theme(axis.text.x = element_text(size = 8),axis.text.y = element_text(size = 8))+
  theme(axis.title.y= element_text(size=12))+theme(axis.title.x = element_text(size = 12))+
  theme(legend.title=element_text(size=5),legend.text=element_text(size=5))+theme(legend.position = "bottom")
p
p2<-ggplot(data=data,aes(x=Compartment,y=RA,
                              group=Genus,color=Genus))+
  geom_point(size=2.5)+
  labs(x="Compartments", y="Relative abundance (%)")+
  geom_xspline(spline_shape = -0.5)+
  scale_x_discrete(limits=c("RS","RE","VE","SE","LE","P"))+
  scale_colour_manual(values=col)+
  theme_bw() +
  theme(axis.text.x = element_text(size = 8),axis.text.y = element_text(size = 8))+
  theme(axis.title.y= element_text(size=12))+theme(axis.title.x = element_text(size = 12))+
  theme(legend.title=element_text(size=5),legend.text=element_text(size=5))+theme(legend.position = "bottom")
p2

library(patchwork)

p+ p2 +
  plot_layout(guides = "collect")+
  plot_annotation(theme = theme(legend.position = "bottom"))

ggplot(data=data,aes(x=Compartment,y=RA,
                     group=Genus,color=Genus))+
  geom_point(size=3)+
  labs(x="Compartments", y="Relative abundance (%)")+
  geom_xspline(spline_shape = -0.25)+
  scale_x_discrete(limits=c("RS","RE","VE","SE","LE","P"))+
  scale_color_manual(values=col)+
  theme_bw() +
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=10),
        legend.text = element_text(color='#333c41',size=10),
        legend.title = element_blank(),
        legend.position = "bottom",
        axis.title= element_text(size=12))
grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
