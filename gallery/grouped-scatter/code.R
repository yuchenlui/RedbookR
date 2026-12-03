
library(ggplot2)
library(ggpmisc)
library(RColorBrewer)
library(grid)
library(scales)
df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)

col<-c("#be0027", "#cf8d2e")
color1 <- colorRampPalette(brewer.pal(11,"PiYG"))(30)
color2 <- colorRampPalette(brewer.pal(11,"PuOr"))(30)
p <- ggplot(df,aes(x,y,fill=group))+
  geom_point(shape=21,size=3,alpha=0.5)+
  geom_smooth(method = "lm",aes(color=group), se=T,
              formula = y ~ x,
              linetype=1,alpha=0.5)+
  stat_poly_eq(formula = y ~ x,
               aes(color=group,label = paste(after_stat(eq.label),
                                 ..rr.label..,sep = "~~~")), parse = TRUE) +
  scale_fill_manual(values = col)+
  scale_color_manual(values = col)+
  theme_bw()+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=12),
        legend.text = element_text(color='#333c41',size=12),
        legend.title = element_blank())+
  labs(x=NULL,y=NULL)
p
grid.raster(alpha(color1, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
p+facet_grid(~group, scales = "free")+
  theme(legend.position = "none")
grid.raster(alpha(color2, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
