
library(ggbump)
library(ggplot2)
library(ggprism)
library(dplyr)
df<-data.frame(
  x=rep(1:6,4),
  y=c(10,12,14,12,14,16, 12,14,12,10,12,12, 14,16,10,14,16,10, 16,10,16,16,10,14),
  z=c(rep('g1',6),rep('g2',6),rep('g3',6),rep('g4',6)))
head(df)

ggplot(df, aes(x = x, y = y, color = z)) +
  geom_bump(size = 1.2)+
  geom_point(size = 10)+
  scale_color_prism(palette = 'candy_bright')+
  theme_void() +
  geom_text(data = df,
            aes(x = x, label = z),
            size = 4, color='white')+
  theme(legend.position = "none")
