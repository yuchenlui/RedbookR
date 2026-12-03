
library(ggplot2)
library(ggpmisc)
library(ggpubr)
library(gghalves)

df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)

col<-c("#0099e5")

p1 <- ggplot(df,aes(x,y,fill=group))+
  geom_point(shape=21,size=3,alpha=0.5)+
  geom_smooth(method = "lm",aes(color=group), se=T,
              formula = y ~ x,
              linetype=1,alpha=0.5)+
  stat_cor(color=col,method = "pearson",label.x = 0.2, label.y = 8.5,size=4)+
  stat_poly_eq(formula = y ~ x,
               aes(color=group,label = paste(after_stat(eq.label),
                                             sep = "~~~")), parse = TRUE) +
  scale_fill_manual(values = col)+
  scale_color_manual(values = col)+
  theme_bw()+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='black',size=12),
        axis.title = element_text(color='black',size=14),
        legend.position = "none")+
  labs(x="The title of x",y="The title of y")
p1

p2 <- ggplot(df,aes(1,y))+
  geom_half_violin(fill="#00d1b2",position = position_nudge(x=0.26),side = "r",width=0.5,color=NA)+
  geom_boxplot(fill="#ff4c4c",width=0.1,size=1.2,outlier.color =NA,position = position_nudge(x=0.2))+
  geom_jitter(fill="#0099e5",shape=21,size=3,width=0.12,alpha=0.5)+
  theme_void()+
  theme(legend.position = "none")
p2
p3 <- ggplot(df,aes(1,x))+
  geom_half_violin(fill="#00d1b2",position = position_nudge(x=0.26),side = "r",width=0.5,color=NA)+
  geom_boxplot(fill="#ff4c4c",width=0.1,size=1.2,outlier.color =NA,position = position_nudge(x=0.2))+
  geom_jitter(fill="#0099e5",shape=21,size=3,width=0.12,alpha=0.5)+
  theme_void()+
  theme(legend.position = "none")+
  coord_flip()
p3

library(aplot)
p1%>%insert_top(p3,height = 0.4)%>%
  insert_right(p2,width = 0.4)
