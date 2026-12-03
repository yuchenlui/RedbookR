
library(ggplot2)
library(reshape2)
library(ggpubr)

df <- read.table("data.txt",header = T, check.names = F)
data=melt(df)
data$G<-rep(c("T","F","H"), each = 24)

p1 <- ggplot(data,aes(G,value))+
  geom_bar(aes(fill=G),color='grey50', stat="summary",
           fun=mean,position="dodge", linewidth = 0.8)+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.2, linewidth = 0.8)+
  labs(x=NULL,y=NULL)+
  scale_fill_manual(values = c("#4c4c4c","#6f6f6f","#ffffff"))+
  geom_signif(comparisons = list(c("F","H"),
                                 c("H","T"),
                                 c("F","T")),
              map_signif_level = T,
              test = "t.test",
              textsize = 6,
              y_position = c(50,55,60),
              tip_length = c(0,0,0),
              size=0.8,color="black")+
  scale_y_continuous(expand = c(0,0), limits = c(0,70), breaks = c(0,10,20,30,40,50,60))+
  theme_classic()+
  theme(axis.text = element_text(size = 14),
        legend.position = "none",
        axis.line = element_line(linewidth = 0.8))
p1

library(ggpattern)
library(patchwork)   # the panel grid at the end uses p1 + p2 | p3 syntax
p2 <- ggplot(data,aes(G,value))+
  geom_bar_pattern(aes(fill=G,pattern=G),color='grey50', stat="summary",
                   fun=mean,position="dodge", linewidth = 0.8,
                   pattern_color = "black",
                   pattern_size = 0.5,
                   pattern_spacing = 0.03)+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.2, linewidth = 0.8)+
  labs(x=NULL,y=NULL)+
  scale_fill_manual(values = c("#4c4c4c","#6f6f6f","#ffffff"))+
  geom_signif(comparisons = list(c("F","H"),
                                 c("H","T"),
                                 c("F","T")),
              map_signif_level = T,
              test = "t.test",
              textsize = 6,
              y_position = c(50,55,60),
              tip_length = c(0,0,0),
              size=0.8,color="black")+
  scale_y_continuous(expand = c(0,0), limits = c(0,70), breaks = c(0,10,20,30,40,50,60))+
  theme_classic()+
  theme(axis.text = element_text(size = 14),
        legend.position = "none",
        axis.line = element_line(linewidth = 0.8))
p2

p3 <- ggplot(data,aes(G,value))+
  geom_bar_pattern(aes(pattern=G),
                   color='grey50', fill = "white",stat="summary",
                   fun=mean,position="dodge", linewidth = 0.8,
                   pattern_color = "white",
                   pattern_fill = "black",
                   pattern_size = 0.5,
                   pattern_spacing = 0.05)+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.2, linewidth = 0.8)+
  labs(x=NULL,y=NULL)+
  geom_signif(comparisons = list(c("F","H"),
                                 c("H","T"),
                                 c("F","T")),
              map_signif_level = T,
              test = "t.test",
              textsize = 6,
              y_position = c(50,55,60),
              tip_length = c(0,0,0),
              size=0.8,color="black")+
  scale_y_continuous(expand = c(0,0), limits = c(0,70), breaks = c(0,10,20,30,40,50,60))+
  theme_classic()+
  theme(axis.text = element_text(size = 14),
        legend.position = "none",
        axis.line = element_line(linewidth = 0.8))
p3

p4 <- ggplot(data,aes(G,value))+
  geom_bar_pattern(aes(pattern_type = G),
                   color='grey50', fill = "white",stat="summary",
                   fun=mean,position="dodge", linewidth = 0.8,
                   pattern = 'polygon_tiling',
                   pattern_key_scale_factor = 1.2,
                   pattern_fill = "white",
                   pattern_color = "black"
                   )+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.2, linewidth = 0.8)+
  labs(x=NULL,y=NULL)+
  geom_signif(comparisons = list(c("F","H"),
                                 c("H","T"),
                                 c("F","T")),
              map_signif_level = T,
              test = "t.test",
              textsize = 6,
              y_position = c(50,55,60),
              tip_length = c(0,0,0),
              size=0.8,color="black")+
  scale_y_continuous(expand = c(0,0), limits = c(0,70), breaks = c(0,10,20,30,40,50,60))+
  theme_classic()+
  theme(axis.text = element_text(size = 14),
        legend.position = "none",
        axis.line = element_line(linewidth = 0.8))+
  scale_pattern_type_manual(values = c("hexagonal", "rhombille",
                                       "pythagorean"))
p4

p5 <- ggplot(data,aes(G,value))+
  geom_bar_pattern(aes(pattern_angle = G),
                   stat="summary",
                   fun=mean,position="dodge", linewidth = 0.8,
                   # 'placeholder' and 'kitten' fetch remote images; 'stripe' and
                   # 'circle' are drawn locally.
                   pattern         = 'stripe',
                   pattern_type    = 'circle',
                   fill            = 'white',
                   colour          = 'black',
                   pattern_spacing = 0.025
  )+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.2, linewidth = 0.8)+
  labs(x=NULL,y=NULL)+
  geom_signif(comparisons = list(c("F","H"),
                                 c("H","T"),
                                 c("F","T")),
              map_signif_level = T,
              test = "t.test",
              textsize = 6,
              y_position = c(50,55,60),
              tip_length = c(0,0,0),
              size=0.8,color="black")+
  scale_y_continuous(expand = c(0,0), limits = c(0,70), breaks = c(0,10,20,30,40,50,60))+
  theme_classic()+
  theme(axis.text = element_text(size = 14),
        legend.position = "none",
        axis.line = element_line(linewidth = 0.8))
p5

p6 <- ggplot(data,aes(G,value))+
  geom_bar_pattern(aes(pattern_fill = G),
                   stat="summary",color='grey50', fill = "white",
                   fun=mean,position="dodge", linewidth = 0.8,
                   pattern       = 'plasma'
  )+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.2, linewidth = 0.8)+
  labs(x=NULL,y=NULL)+
  geom_signif(comparisons = list(c("F","H"),
                                 c("H","T"),
                                 c("F","T")),
              map_signif_level = T,
              test = "t.test",
              textsize = 6,
              y_position = c(50,55,60),
              tip_length = c(0,0,0),
              size=0.8,color="black")+
  scale_y_continuous(expand = c(0,0), limits = c(0,70), breaks = c(0,10,20,30,40,50,60))+
  theme_classic()+
  theme(axis.text = element_text(size = 14),
        legend.position = "none",
        axis.line = element_line(linewidth = 0.8))
p6

(p1+p2+p3)/(p4+p5+p6)
