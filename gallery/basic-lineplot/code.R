
library(ggplot2)
library(reshape2)
library(ggprism)
library(ggalt)
df <- data.frame(
  y1=c(2,5,6,7,8,6,7,10,4),
  y2=c(10,12,14,15,10,12,13,9,10),
  y3=c(7,8,9,6,4,8,9,3,6)
)
data=melt(df)
data$x<-rep(c(1,2,3,4,5,6,7,8,9))
colnames(data)=c("group","y","x")
p1<-ggplot(data, aes(x, y, group=group, color=group, shape=group,linetype=group))+
  geom_point(size=3)+
  geom_line(size=1)
p1
p1+scale_linetype_manual(values = c(y1 = 4, y2 = 1, y3 = 3))
p1+scale_color_manual(values = c('#ec1c24','#fdbd10','#0066b2'))
p1+scale_shape_manual(values = c(17,18,19))
p1+theme_bw()
p1+theme(legend.title = element_blank(),
      legend.text = element_text(family = 'serif'),
      legend.position = c(0.05,0.9),
      legend.direction = "vertical")
ggplot(data, aes(x, y, group=group, color=group, shape=group))+
  geom_point(size=3)+
  geom_xspline(spline_shape = -0.3,size=1)

ggplot(data, aes(x, y, group=group, color=group, shape=group,linetype=group))+
  geom_point(size=3)+
  geom_xspline(spline_shape = -0.3,size=1)+
  scale_color_manual(values = c('#ec1c24','#fdbd10','#0066b2'))+
  theme_prism(palette = "candy_soft",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  theme(legend.title = element_blank(),
        legend.text = element_text(family = 'serif'),
        legend.position = c(0.9,0.9),
        legend.direction = "vertical")+
  labs(title = "XXX",
       subtitle = "XXXXXXX",
       x = "XXXXX",
       y = "XXXXX")
