
library(ggplot2)
library(ggsignif)
library(gghalves)
df <- read.table("data.txt",header = 1)
df$group <- factor(df$group,levels = c("A","B","C","D"))

ggplot(df,aes(group,value,fill=group))+
  geom_half_violin(position = position_nudge(x=0.25),side = "r",width=0.8,color=NA)+
  geom_boxplot(width=0.4,size=1.2,outlier.color =NA)+
  geom_jitter(aes(fill=group),shape=21,size=2.5,width=0.2)+
  geom_hline(yintercept = 0, linetype = 2, color = "red",linewidth=1)+
  geom_hline(yintercept = 80, linetype = 2, color = "red",linewidth=1)+
  geom_signif(comparisons = list(c("A","B"),
                                 c("A","C"),
                                 c("C","D")),
              map_signif_level = T,
              test = t.test,
              y_position = c(100,120,130),
              tip_length = c(0,0,0,0,0,0),
              size=1,color="black",textsize = 7)+
  scale_y_continuous(limits = c(-20,140),breaks = c(0,40,80,120))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        panel.border = element_rect(size = 1),
        axis.text.x = element_text(color = "black", size = 13),
        axis.text.y = element_text(color = "black",size = 13),
        legend.position = "none",
        axis.ticks = element_line(color="black",linewidth = 1))+
  labs(x=NULL,y=NULL)+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00","#79ceb8","#e95f5c"))
