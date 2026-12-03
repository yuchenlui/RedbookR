
library(ggplot2)
library(ggprism)
df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)
p1<-ggplot(df)+
  geom_line(aes(date, Jan),size=0.8,color="red")+
  theme_prism(palette = "candy_soft",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_x_continuous(breaks=seq(1,31, 3))+
  labs(title = "Jan",
       x = "Date",
       y = "Value")
p1
p2<-ggplot(df)+
  geom_line(aes(date, Feb),size=0.8,color="green")+
  theme_prism(palette = "candy_soft",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_x_continuous(breaks=seq(1,31, 3))+
  labs(title = "Feb",
       x = "Date",
       y = "Value")
p2
p3<-ggplot(df)+
  geom_line(aes(date, Mar),size=0.8,color="blue")+
  theme_prism(palette = "candy_soft",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_x_continuous(breaks=seq(1,31, 3))+
  labs(title = "Mar",
       x = "Date",
       y = "Value")
p3
p4<-ggplot(df)+
  geom_line(aes(date, Apr),size=0.8,color="yellow")+
  theme_prism(palette = "candy_soft",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_x_continuous(breaks=seq(1,31, 3))+
  labs(title = "Apr",
       x = "Date",
       y = "Value")
p4

library(cowplot)
plot_grid(p1,p2,p3,p4,ncol=2)
