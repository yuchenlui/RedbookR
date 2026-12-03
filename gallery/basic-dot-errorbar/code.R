
library(ggplot2)
library(reshape2)
df <- read.table("data2.txt",header = T, check.names = F)
data=melt(df)
data$er=data$value/10
ggplot(data,aes(variable,value))+
  geom_point(aes(color=variable),size=3)+
  facet_wrap(~ group, ncol =3)+
  geom_errorbar(aes(ymin = value-er, ymax = value+er,color=variable),
                width = 0.2,position = position_dodge(width = 0.8),cex=1.2)+
  labs(x="",y=NULL)+
  theme_bw()+
  theme(panel.grid=element_blank(),
        axis.text.y=element_text(color='black',size=10),
        axis.text.x=element_blank(),
        axis.ticks.x = element_blank(),
        legend.text = element_text(color='black',size=12),
        legend.title = element_text(color='red',size=13),
        strip.background.x = element_rect(fill = "#0081b4", color = "black"))+
  scale_y_continuous(expand = c(0, 0), limit = c(5, 23))+
  scale_color_manual(values=c("#004a77","#00adee","#ff8100","red"))
