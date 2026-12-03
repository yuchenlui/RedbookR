
library(ggplot2)
library(RColorBrewer)
library(grid)
library(scales)
library(ggprism)

df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)

p1 <- ggplot(df) +
  geom_segment(aes(x=group, xend=group, y=value1,
                   yend=value2), color="grey",size=1) +
  geom_point( aes(x=group, y=value1), color='#ff9900', size=4 ) +
  geom_point( aes(x=group, y=value2), color='#146eb4', size=4 ) +
  theme_prism(palette = "pearl",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 14,
              base_line_size = 0.8,
              axis_text_angle = 45) +
  theme(legend.position = "none") +
  xlab("XXXX") +
  ylab("XXXX") +
  ggtitle("Dumbbell Chart")

p1

p2<-p1+  coord_flip()
p2

p3 <- ggplot(df) +
  geom_segment(aes(x=group, xend=group, y=85, yend=value1), color="grey",size=1) +
  geom_point( aes(x=group, y=value1), size=4,color='red' ) +
  geom_hline(yintercept = 85, lty=2,color = 'grey', lwd=0.8) +
  theme_prism(palette = "pearl",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 14,
              base_line_size = 0.8,
              axis_text_angle = 45) +
  theme(legend.position = "none") +
  xlab("XXXX") +
  ylab("XXXX") +
  ggtitle("Lollipop Chart")

p3

p4 <- ggplot(df) +
  geom_segment(aes(x=group, xend=group, y=120, yend=value2), color="grey",size=1) +
  geom_point( aes(x=group, y=value2,color=group), size=4 ) +
  geom_hline(yintercept = 120, lty=2,color = 'grey', lwd=0.8) +
  theme_prism(palette = "pearl",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 14,
              base_line_size = 0.8,
              axis_text_angle = 45) +
  theme(legend.position = "none") +
  xlab("XXXX") +
  ylab("XXXX") +
  ggtitle("Lollipop Chart")

p4

cowplot::plot_grid(p1, p2, p3, p4, ncol = 2)

col <- colorRampPalette(brewer.pal(11,"Spectral"))(21)
color <- colorRampPalette(brewer.pal(11,"BrBG"))(30)
p1 <- ggplot(df) +
  geom_hline(yintercept = 120, lty=4,color = '#00a4e4', lwd=1) +
  geom_segment(aes(x=group, xend=group, y=120, yend=value2), color="#cf8d2e",size=1.5,lty=1) +
  geom_point( aes(x=group, y=value2,fill=group), size=4,shape=21,color="black" ) +
  scale_fill_manual(values = col)+
  theme_bw() +
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=10),
        legend.text = element_text(color='#333c41',size=10),
        legend.title = element_blank(),
        legend.position = "none",
        axis.title= element_text(size=12),
        axis.text.x=element_text(angle = 45,vjust = 1,hjust = 1))+
  labs(x=NULL,y=NULL)
p2 <- ggplot(df) +
  geom_segment(aes(x=group, xend=group, y=value1,
                   yend=value2), color="#d4c99e",size=1.5) +
  geom_point( aes(x=group, y=value1), color='#ff9900', size=4 ) +
  geom_point( aes(x=group, y=value2), color='#146eb4', size=4 ) +
  theme_bw() +
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=10),
        legend.text = element_text(color='#333c41',size=10),
        legend.title = element_blank(),
        legend.position = "none",
        axis.title= element_text(size=12),
        axis.text.x=element_text(angle = 45,vjust = 1,hjust = 1))+
  labs(x=NULL,y=NULL)
cowplot::plot_grid(p2,p1,ncol = 2)
grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
