
library(ggplot2)
library(reshape2)
library(dplyr)
data1 <- read.table("data1.txt",header = 1,check.names = F,sep = "\t")
data2 <- read.table("data2.txt",header = 1,check.names = F,sep = "\t")

df1 <- melt(data1,id.vars = c("sample","group"))
df1$sample <- factor(df1$sample,levels = rev(data1$sample))
df1$group <- factor(df1$group,levels = c("A","B","C","D","E","F"))
df1$facet <- rep("Community-weighted trait means",times=132)
df2 <- melt(data2,id.vars = "sample")
df2$sample <- factor(df2$sample,levels = rev(data1$sample))
df2$group <- rep(c("Control","Warming"),each=66)

p <- ggplot(df1,aes(sample,value))+
  stat_boxplot(aes(color=group),geom = "errorbar", width=0.3,size=0.5)+
  geom_boxplot(aes(fill=group,color=group),outlier.shape = 18,size=0.5)
p
df1 %>%
  group_by(sample) %>%
  summarise(mean_value=mean(value)) %>%
  cbind(ggplot_build(p)$data[[1]]) -> mean
p1 <- ggplot(df1,aes(sample,value))+
  geom_hline(yintercept = 0, linetype = 2, color = "grey60",linewidth=0.8)+
  stat_boxplot(aes(color=group),geom = "errorbar", width=0.3,size=0.6)+
  geom_boxplot(aes(fill=group,color=group),outlier.shape = 18,size=0.6)+
  geom_segment(mean,
               mapping=aes(x=xmin-0.25,xend=xmax+0.25,y=mean_value,yend=mean_value),
               color="white",size=0.5)+
  coord_flip()+
  scale_fill_manual(values = c("#e3ac6d","#9d7bb8","#6caf83","#d9586e","#3c74bb","#f85b2b"))+
  scale_color_manual(values = c("#e3ac6d","#9d7bb8","#6caf83","#d9586e","#3c74bb","#f85b2b"))+
  scale_y_continuous(limits = c(-100, 100))+
  theme_bw()+
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.text = element_text(color = "black",size=10),
        strip.background = element_rect(fill = "grey", color = "transparent"),
        strip.text = element_text(color="black",size=10))+
  labs(y="Response to warming (%)",x=NULL)+
  annotate("rect", xmin = 0, xmax = 6.5, ymin = -Inf, ymax = Inf, alpha = 0.2,fill="#d7ebce") +
  annotate("rect", xmin = 6.5, xmax = 20.5, ymin = -Inf, ymax = Inf, alpha = 0.2,fill="#bcced6") +
  annotate("rect", xmin = 20.5, xmax = 23, ymin = -Inf, ymax = Inf, alpha = 0.2,fill="#ffdc80")+
  annotate('text', label = '**', x =21, y =5, angle=-90, size =5,color="black")+
  annotate('text', label = '***', x =2, y =55, angle=-90, size =5,color="black")+
  annotate('text', label = '***', x =19, y =65, angle=-90, size =5,color="black")+
  annotate('text', label = '***', x =16, y =35, angle=-90, size =5,color="black")+
  annotate('text', label = '***', x =9, y =35, angle=-90, size =5,color="black")+
  annotate('text', label = '***', x =5, y =100, angle=-90, size =5,color="black")+
  facet_grid(~ facet)
p1

library(Rmisc)
mean2 <- summarySE(df2, measurevar = "value", groupvars = c("sample", "group"))
mean2
mean2$sample <- factor(mean2$sample,levels = rev(data2$sample))
mean2$facet <- rep("Functional diversity",times=44)
p2 <- ggplot(mean2, aes(sample,value, color = group)) +
  geom_errorbar(aes(ymin = value- se, ymax = value + se),
                width = 0,position = position_dodge(0.8),linewidth=0.5) +
  geom_point(position = position_dodge(0.8),shape=18,size=3)+
  coord_flip()+
  scale_y_continuous(limits = c(30, 110))+
  theme_bw()+
  theme(legend.position = c(0.8,0.95),
        legend.background = element_blank(),
        legend.key = element_blank(),
        panel.grid = element_blank(),
        axis.text.x = element_text(color = "black",size=10),
        axis.text.y = element_blank(),
        axis.ticks.y = element_blank(),
        strip.background = element_rect(fill = "grey", color = "transparent"),
        strip.text = element_text(color="black",size=10))+
  labs(y="Functional dispersion values",x=NULL,color=NULL)+
  scale_color_manual(values = c("#7fc190","#efb684"))+
  annotate("rect", xmin = 0, xmax = 6.5, ymin = -Inf, ymax = Inf, alpha = 0.2,fill="#d7ebce") +
  annotate("rect", xmin = 6.5, xmax = 20.5, ymin = -Inf, ymax = Inf, alpha = 0.2,fill="#bcced6") +
  annotate("rect", xmin = 20.5, xmax = 23, ymin = -Inf, ymax = Inf, alpha = 0.2,fill="#ffdc80")+
  annotate('text', label = '**', x =11, y =80, angle=-90, size =5,color="black")+
  geom_segment(x = 10.5, xend = 11.5, y = 78, yend = 78,color = "black", size = 0.8)+
  facet_grid(~ facet)
p2
library(aplot)
p1%>%insert_right(p2,width = 1)
