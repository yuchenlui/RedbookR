
library(ggplot2)
library(formattable)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")
df$group <- factor(df$group, levels = df$group[1:10])
p1 <- ggplot(df, aes(sample, value, fill = group))+
  geom_col(width = 0.6, color = ifelse(df$`Special marking`==1,
                                       "black", "transparent"),
           linetype = ifelse(df$`Special marking`==1, 2, 0))+
  labs(y = "Absolute quantity value", x = NULL, fill = NULL)+
  scale_y_continuous(expand = c(0,0), limits = c(0, 320),
                     breaks = c(50,100,150,200,250,300))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(size = 10, color = "black",
                                   angle = 45, vjust = 1, hjust = 1),
        axis.text.y = element_text(size = 10, color = "black"),
        axis.title.y = element_text(size = 12, color = "black"))+
  scale_fill_manual(values = c("#ffaaaa", "#ffc2e5","#ebffac","#c1f1fc","#00c7f2",
                               "#c2ff00", "#ff0092","#ffed00","#ff0000","#cd595a"),
                    guide=guide_legend(keywidth=1, keyheight=1))
p1

data <- aggregate(value ~ group, df, sum)
data$Rel <- data$value/sum(data$value)
data$per <- percent (data$Rel,1)
data$group <- factor(data$group, levels = levels(df$group))
data$ymax<-cumsum(data$Rel)
data$ymin<-c(0,head(data$ymax,n=-1))
data$labelposition<-(data$ymax + data$ymin)/2
p2 <- ggplot(data,aes(ymax=ymax,ymin=ymin,
              xmax=3,xmin=2))+
  geom_rect(aes(fill=group))+
  geom_text(x=2.5,aes(y=labelposition,label=per),size=3, color = "black")+
  xlim(1,3)+
  coord_polar(theta="y")+
  theme_void()+
  theme(legend.position = "none")+
  scale_fill_manual(values = c("#ffaaaa", "#ffc2e5","#ebffac","#c1f1fc","#00c7f2",
                               "#c2ff00", "#ff0092","#ffed00","#ff0000","#cd595a"))
p2

p1 + annotation_custom(grob=ggplotGrob(p2),xmin = 3.5, xmax = 6.5, ymin=150, ymax=320)
