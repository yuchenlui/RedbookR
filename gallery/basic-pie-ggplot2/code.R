
df<-data.frame(
  group=c('A', 'B', 'C', 'D', 'E'),
  value=c(55,75,20,60,100))

col<-rainbow(5)
pie(df$value,
    labels = df$group,
    radius = 0.9,
    main = 'Pie',
    clockwise = FALSE,
    col = col)
legend("topright", df$group, cex = 0.8,fill = col)

pie(df$value,
    labels = df$group,
    radius = 0.9,
    main = 'Pie',
    clockwise = FALSE,
    density = 20,
    angle = 45,
    col = rainbow(5))

library(ggplot2)
ggplot(df, aes(x="", y = value, fill = group))+
  geom_bar(width = 1, stat = "identity",color="white")+
  coord_polar('y')+
  theme_void()+
  scale_fill_manual(values=rainbow(5))+
  geom_text(aes(y = sum(value)-cumsum(value)+value/2,
                    label = scales::percent(value/sum(value))), size=4.5)

df1<-mtcars
library(ggstatsplot)
ggpiestats(df1, 'vs',
           direction = 1,
           title = "Pie",
           factor.levels = df1$vs,
           slice.label = 'percentage',
           perc.k = 2,
           results.subtitle = F)

library(plotrix)
col<-rainbow(5)
pie3D(df$value,
      labels = df$group,
      theta = pi/5,
      labelcex=1.2,
      main = "3D pie",
      explode = 0.1,
      height = 0.08,
      radius = 1,
      col = rainbow(5))
legend("topright", df$group, cex = 0.8,fill = col)

library(ggpubr)
ggpie(df, "value",
      label = "group",
      lab.pos = 'in',
      lab.font = c(5, 'white'),
      fill = "group",
      color = "grey",
      palette = rainbow(5))

col<-rainbow(5)
fan.plot(df$value,
         radius=1,
         col=col,
         labels=df$group,
         label.radius=1.1,
         align="left",
         main="Fan plot")
legend("right", df$group, cex = 0.9,fill = col)
