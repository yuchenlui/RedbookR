
library(waterfalls)
library(ggthemes)
library(ggplot2)
library(RColorBrewer)
library(grid)
library(scales)

df<-data.frame(
  A=LETTERS[1:10],
  B=c(5,2,-3,-2,5,8,-4,3,6,-15))

color <- colorRampPalette(brewer.pal(11,"PuOr"))(30)
col = ifelse(df$B>0, "#eb2226", "#00aaff")
waterfall(values = df$B,
          labels = df$A,
          rect_width = 0.7,
          draw_lines = T,
          linetype = 2,
          rect_border = "#333c41",
          fill_by_sign = F,
          fill_colours = col,
          calc_total = T,
          total_rect_color = "#2db928",
          total_rect_text_color = "white",
          total_axis_text = 'Total')+
  theme_tufte()+
  theme(axis.text=element_text(color='#333c41',size=12),
        legend.position = "none")+
  labs(x=NULL,y=NULL)
grid.raster(alpha(color, 0.2),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
