
library(packcircles)
library(ggplot2)

df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)

df1 <- circleProgressiveLayout(df$size, sizetype='area')
data = cbind(df, df1)
df1$group <- df$group
plot(data$radius^2, data$size)
data1 <- circleLayoutVertices(df1,
                               npoints=50,
                               idcol=4,
                               sizetype = "radius")
data1$G <- rep(1:150,each=51)
ggplot() +
  geom_point(data=data,aes(x,y,size=size),color = "black")+
  scale_size(range = c(1,10))+
  geom_polygon(data = data1,
               aes(x, y, group = G,
                   fill=as.factor(id)),
               color = "white") +
  scale_fill_manual(values = c("#d20962","#f47721","#7ac143","#00a78e","#00bce4","#7d3f98")) +
  theme_void() +
  theme(legend.position="right") +
  labs(fill="Group")+
  coord_equal()
