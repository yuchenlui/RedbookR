
library(ggplot2)
library(ggpmisc)
library(ggpubr)
library(RColorBrewer)
library(grid)
library(scales)
df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)

col<-c("#1e90ff", "#cb78a6","#e6cf00","#fe0076","#28e5a1")
color1 <- colorRampPalette(brewer.pal(11,"PiYG"))(30)
p1 <- ggplot()+
  geom_point(df,mapping=aes(x,y,color=group),size=2,alpha=0.7)+
  geom_smooth(df,mapping=aes(x,y),method = "lm",
              formula = y ~ x,se=F,
              linetype=1,alpha=0.5)+
  stat_cor(df,mapping=aes(x,y),method = "pearson",label.x = 0, label.y = 15,color="black",size=4)+
  stat_poly_eq(df,mapping=aes(x,y,label = ..eq.label..),
               formula = y ~ x, parse = T,color="black",
               geom = "text",label.x = 0,label.y = 10, hjust = 0,size=4)+
  scale_color_manual(values = col)+
  theme_classic()+
  theme(axis.text=element_text(color='black',size=12),
        legend.text = element_text(color='black',size=12),
        legend.title = element_blank(),
        legend.position = c(0.95,0.85),
        legend.background = element_blank())+
  labs(x=NULL,y=NULL)
p1
p2 <- ggplot()+
  geom_point(df,mapping=aes(x,y,color=group),size=2,alpha=0.5)+
  geom_smooth(df,mapping=aes(x,y,color=group),method = "lm",
              formula = y ~ x,se=F,
              linetype=1)+
  stat_cor(df,mapping=aes(x,y),color="black",method = "pearson",label.x = 0, label.y = 15,size=4)+
  stat_poly_eq(df,mapping=aes(x,y,label = ..eq.label..),color="black",
               formula = y ~ x, parse = T,
               geom = "text",label.x = 0,label.y = 10, hjust = 0,size=4)+
  scale_color_manual(values = col)+
  theme_classic()+
  theme(axis.text=element_text(color='black',size=12),
        legend.text = element_text(color='black',size=12),
        legend.title = element_blank())+
  labs(x=NULL,y=NULL)+
  facet_grid(~group, scales = "fixed")+
  theme(legend.position = "none",
        strip.background=element_blank(),
        strip.text = element_blank())

p2
cowplot::plot_grid(p2,p1,ncol = 1)
grid.raster(alpha(color1, 0.1),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
