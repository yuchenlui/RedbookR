
library(ggplot2)
library(ggpmisc)
library(RColorBrewer)
library(grid)
library(scales)
df <- read.table("data.txt",sep = "\t",header=1,check.names=FALSE)
df2 <- read.table("data2.txt",sep = "\t",header=1,check.names=FALSE)
col<-c("#be0027", "#cf8d2e")
color1 <- colorRampPalette(brewer.pal(11,"PiYG"))(30)
color2 <- colorRampPalette(brewer.pal(11,"PuOr"))(30)

p <- ggplot(df,aes(x,y,fill=group))+
  geom_point(shape=21,size=3,alpha=0.5)+
  geom_smooth(method = "lm",aes(color=group),
              formula = y ~ poly(x, 3, raw = TRUE),
              linetype=1,alpha=0.5)+
  stat_poly_eq(formula = y ~ poly(x, 3, raw = TRUE),
               aes(color=group,label = paste(after_stat(eq.label),
                                             after_stat(adj.rr.label),
                                             sep = "~~~")),
               parse = TRUE,label.x = "left") +
  scale_fill_manual(values = col)+
  scale_color_manual(values = col)+
  theme_bw()+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=12),
        legend.text = element_text(color='#333c41',size=12),
        legend.title = element_blank(),
        legend.position = 'none')+
  labs(x=NULL,y=NULL)
p
p2 <- ggplot(df2,aes(x,y,fill=group))+
  geom_point(shape=21,size=3,alpha=0.5)+
  geom_smooth(method = "lm",aes(color=group),
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.5)+
  stat_poly_eq(formula = y ~ poly(x, 2, raw = TRUE),
               aes(color=group,label = paste(after_stat(eq.label),
                                             after_stat(adj.rr.label),
                                             ..p.value.label..,sep = "~~~")),
               parse = TRUE,label.x = "right",label.y = "bottom") +
  scale_fill_manual(values = col)+
  scale_color_manual(values = col)+
  theme_bw()+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=12),
        legend.text = element_text(color='#333c41',size=12),
        legend.title = element_blank(),
        legend.position = c(0.9,0.9))+
  labs(x=NULL,y=NULL)
p2

cowplot::plot_grid(p,p2,labels = c('A','B'))
grid.raster(alpha(color1, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
