
library(ggplot2)
library(ggsignif)
library(ggpubr)
library(ggbreak)
data <- read.table("data.txt",check.names = T,header = 1)
data$group <- factor(data$group,levels = c("OT-II","OT-I"))
ggplot(data,aes(sample,value))+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.15,size=1)+
  geom_bar(aes(fill=group),color="black",stat="summary",fun=mean,position="dodge",size=0.5)+
  geom_jitter(color="black",size = 2.5,width = 0.2,alpha=0.9)+
  geom_signif(comparisons = list(c("IM","TC")),
              map_signif_level=T,
              tip_length=0,
              y_position = 1200,
              size=1,
              test = "t.test")+
  facet_wrap(~group)+
  scale_fill_manual(values = c("#009700","#fa3f3f"))+
  theme_classic()+
  theme(axis.line = element_line(size = 1),
        axis.text.x = element_text(color = "black", angle = 90,vjust = 0.5,hjust = 1,size = 15),
        axis.text.y = element_text(color = "black",size = 15),
        axis.ticks = element_line(color = "black",size = 1),
        legend.position = "none",
        strip.background = element_blank(),
        strip.text = element_text(color = "black",size = 16),
        axis.title = element_text(color = "black",size = 18))+
  labs(x=NULL,y="cells per"~mm^2)+
  scale_y_break(c(10,45),
                scales=1.2,
                ticklabels=c(50,100),
                space=0.2)+
  scale_y_break(c(100,600),
                scales=2.5,
                ticklabels=c(600,800,1200),
                space=0.2)
