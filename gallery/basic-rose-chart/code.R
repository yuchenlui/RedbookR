
library(ggplot2)
library(ggthemes)
library(RColorBrewer)
library(grid)
library(scales)
df <- read.table("data1.txt",header = T, check.names = F)
col <- colorRampPalette(brewer.pal(9,"Set1"))(7)
color <- colorRampPalette(brewer.pal(11,"BrBG"))(30)
ggplot(df, aes(x = sample, y = value, fill = sample)) +
  geom_bar(stat = "identity", color = "white",
           lwd = 1, show.legend = FALSE,width = 0.6)+
  geom_text(aes(y=value+5,label=value,color=sample))+
  scale_fill_manual(values = col)+
  scale_color_manual(values = col)+
  theme_pander()+
  coord_polar()+
  theme(axis.text.y = element_blank(),
        axis.ticks.y =element_blank(),
        axis.text.x = element_text(color='black',size=15),
        legend.position = "none",
        panel.grid.major.x = element_blank())+
  labs(y=NULL,x=NULL)
grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)

ggplot(df, aes(x = sample, y = value, fill = group)) +
  geom_bar(stat = "identity", color = "white",
           lwd = 1, show.legend = T,width = 0.6)+
  geom_text(aes(y=value+5,label=value,color=group),show.legend = F)+
  scale_fill_manual(values = col)+
  scale_color_manual(values = col)+
  theme_pander()+
  coord_polar()+
  theme(axis.text.y = element_blank(),
        axis.ticks.y =element_blank(),
        axis.text.x = element_text(color='black',size=15),
        legend.position = "right",
        panel.grid.major.x = element_blank())+
  labs(y=NULL,x=NULL)
grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
