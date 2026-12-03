
library(ggplot2)
library(formattable)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")
head(df)

data1 <- aggregate(value ~ group1, df, sum)
data1$Rel <- data1$value/sum(data1$value)
data1$per <- percent (data1$Rel,1)
data1$group1 <- factor(data1$group1, levels = c("g1","g2","g3","g4","g5"))
data1$ymax<-cumsum(data1$Rel)
data1$ymin<-c(0,head(data1$ymax,n=-1))
data1$labelposition<-(data1$ymax + data1$ymin)/2

data2 <- aggregate(value ~ group2, df, sum)
data2$Rel <- data2$value/sum(data2$value)
data2$per <- percent (data2$Rel,1)
data2$group2 <- factor(data2$group2, levels = c("A","B","C"))
data2$ymax<-cumsum(data2$Rel)
data2$ymin<-c(0,head(data2$ymax,n=-1))
data2$labelposition<-(data2$ymax + data2$ymin)/2

data3 <- aggregate(value ~ group3, df, sum)
data3$Rel <- data3$value/sum(data3$value)
data3$per <- percent (data3$Rel,1)
data3$group3 <- factor(data3$group3, levels = c("G1","G2"))
data3$ymax<-cumsum(data3$Rel)
data3$ymin<-c(0,head(data3$ymax,n=-1))
data3$labelposition<-(data3$ymax + data3$ymin)/2

p1 <- ggplot(data1,aes(ymax=ymax,ymin=ymin,
                xmax=3,xmin=2))+
  geom_rect(aes(fill=group1))+
  geom_text(x=2.5,aes(y=labelposition,label=paste0(group1,"\n(",per,")")),size=4, color = "black")+
  xlim(1,3)+
  coord_polar(theta="y")+
  theme_void()+
  theme(legend.position = "none")+
  scale_fill_manual(values = c("#ffaaaa", "#ffc2e5","#ebffac","#c1f1fc","#00c7f2"))
p1
p2 <- p1+ylim(0,1.1)
p2

p3 <- ggplot()+
  geom_rect(data=data2,aes(ymax=ymax,ymin=ymin,
                      xmax=2,xmin=0,
                      fill=group2),
            color="white",linewidth=1)+
  geom_rect(data=data1,aes(ymax=ymax,ymin=ymin,
                      xmax=3.5,xmin=2,
                      fill=group1),
            color="white",linewidth=1,alpha=0.4)+
  geom_text(data=data2,aes(x=1,
                           y=labelposition,
                           label=paste0(group2,"\n(",per,")")),
            size=4, color = "black")+
  geom_text(data=data1,aes(x=2.75,
                           y=labelposition,
                           label=paste0(group1,"\n(",per,")")),
            size=3, color = "black")+
  xlim(0,3.5)+
  coord_polar(theta="y")+
  theme_void()+
  theme(legend.position = "none")+
  scale_fill_manual(values = c("A"="#ffc168","B"="#2dde98","C"="#1cc7d0",
                               "g1"="#ffc168","g2"="#ffc168","g3"="#2dde98",
                               "g4"="#1cc7d0","g5"="#1cc7d0"))
p3

p4 <- p3+ylim(0,1.1)
p4

p5 <- ggplot()+
  geom_rect(data=data3,aes(ymax=ymax,ymin=ymin,
                           xmax=2,xmin=0,
                           fill=group3),
            color="white",linewidth=1)+
  geom_rect(data=data2,aes(ymax=ymax,ymin=ymin,
                           xmax=3.5,xmin=2,
                           fill=group2),
            color="white",linewidth=1,alpha=0.6)+
  geom_rect(data=data1,aes(ymax=ymax,ymin=ymin,
                           xmax=5,xmin=3.5,
                           fill=group1),
            color="white",linewidth=1,alpha=0.3)+
  geom_text(data=data3,aes(x=1,
                           y=labelposition,
                           label=paste0(group3,"\n(",per,")")),
            size=3.5, color = "black")+
  geom_text(data=data2,aes(x=2.75,
                           y=labelposition,
                           label=paste0(group2,"\n(",per,")")),
            size=3, color = "black")+
  geom_text(data=data1,aes(x=4.25,
                           y=labelposition,
                           label=paste0(group1,"\n(",per,")")),
            size=3, color = "black")+
  xlim(0,5)+
  coord_polar(theta="y")+
  theme_void()+
  theme(legend.position = "none")+
  scale_fill_manual(values = c("G1"="#ff4e00","G2"="#01cd74",
                               "A"="#ff4e00","B"="#ff4e00","C"="#01cd74",
                               "g1"="#ff4e00","g2"="#ff4e00","g3"="#ff4e00",
                               "g4"="#01cd74","g5"="#01cd74"))
p5
p6 <- p5+ylim(0,1.1)
p6

library(patchwork)
library(dplyr)
(p1+p3+p5)/(p2+p4+p6)
