
library(ggplot2)
library(dplyr)
library(gghalves)

df <- read.table("data.txt",header = T, check.names = F)

df %>%
  group_by(Group, Period) %>%
  summarise(p_value = t.test(value[G == "CG"], value[G == "EG"])$p.value)->df1

ggplot(df)+
  geom_half_violin(data=df[df$Group=="groupA"&df$G=="CG",],
                   aes(Period, value,fill=G),
                   side = "l",
                   width=0.8,
                   alpha=0.7,
                   color=NA)+
  stat_summary(data=df[df$Group=="groupA"&df$G=="CG",],
               aes(Period, value),
               position = position_nudge(x=-0.1),
               fun = "mean", geom = "point",size=2)+
  stat_summary(data=df[df$Group=="groupA"&df$G=="CG",],
               aes(Period, value),
               position = position_nudge(x=-0.1),
               color="grey10",fun.data = "mean_cl_normal",
               geom = "errorbar",
               width = 0.05,size=0.8) +
  geom_half_violin(data=df[df$Group=="groupA"&df$G=="EG",],
                   aes(Period, value,fill=G),
                   side = "r",
                   width=0.8,alpha=0.7,
                   color=NA)+
  stat_summary(data=df[df$Group=="groupA"&df$G=="EG",],
               aes(Period, value),position = position_nudge(x=0.1),
               fun = "mean", geom = "point",size=2)+
  stat_summary(data=df[df$Group=="groupA"&df$G=="EG",],
               aes(Period, value),position = position_nudge(x=0.1),
               color="grey10",fun.data = "mean_cl_normal",
               geom = "errorbar",
               width = 0.05,size=0.8)+
  annotate("text", x = 1 , y = 128,label = "ns", size= 5,color = "black")+
  annotate("text", x = 2 , y = 150,label = "***", size= 5,color = "black")+
  labs(y="This is y-axis",x=NULL,fill=NULL,title = "groupA")+
  theme_bw()+
  theme(axis.text.x = element_text(angle = 25, vjust = 1, hjust = 1,size = 11),
        axis.text.y = element_text(size = 11),
        axis.title = element_text(size = 13),
        legend.position = c(0.9,0.2),
        legend.background = element_blank())+
  scale_fill_manual(values = c("#ff4e00","#01cd74"))->p1
p1

ggplot(df)+
  geom_half_violin(data=df[df$Group=="groupB"&df$G=="CG",],
                   aes(Period, value,fill=G),
                   side = "l",
                   width=0.8,
                   alpha=0.7,
                   color=NA)+
  stat_summary(data=df[df$Group=="groupB"&df$G=="CG",],
               aes(Period, value),
               position = position_nudge(x=-0.1),
               fun = "mean", geom = "point",size=2)+
  stat_summary(data=df[df$Group=="groupB"&df$G=="CG",],
               aes(Period, value),
               position = position_nudge(x=-0.1),
               color="grey10",fun.data = "mean_cl_normal",
               geom = "errorbar",
               width = 0.05,size=0.8) +
  geom_half_violin(data=df[df$Group=="groupB"&df$G=="EG",],
                   aes(Period, value,fill=G),
                   side = "r",
                   width=0.8,alpha=0.7,
                   color=NA)+
  stat_summary(data=df[df$Group=="groupB"&df$G=="EG",],
               aes(Period, value),position = position_nudge(x=0.1),
               fun = "mean", geom = "point",size=2)+
  stat_summary(data=df[df$Group=="groupB"&df$G=="EG",],
               aes(Period, value),position = position_nudge(x=0.1),
               color="grey10",fun.data = "mean_cl_normal",
               geom = "errorbar",
               width = 0.05,size=0.8)+
  annotate("text", x = 1 , y = 115,label = "ns", size= 5,color = "black")+
  annotate("text", x = 2 , y = 130,label = "***", size= 5,color = "black")+
  labs(y="This is y-axis",x=NULL,fill=NULL,title = "groupB")+
  theme_bw()+
  theme(axis.text.x = element_text(angle = 25, vjust = 1, hjust = 1,size = 11),
        axis.text.y = element_text(size = 11),
        axis.title = element_text(size = 13),
        legend.position = c(0.9,0.2),
        legend.background = element_blank())+
  scale_fill_manual(values = c("#ff4e00","#01cd74"))->p2
p2

library(patchwork)
p1+p2
