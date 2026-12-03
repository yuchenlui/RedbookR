
library(ggplot2)
library(tidyverse)
library(ggsignif)
library(gghalves)

df <- data.frame(
  A = c(2,5,6,5,4,8,6,3,8,9),
  B = c(15,10,5,18,12,13,16,14,10,9),
  C = c(1,3,6,5,2,3,6,2,4,1),
  D = c(20,15,14,16,10,22,18,10,11,12)
)
head(df)

df <- df %>%
  gather(key = 'group',value = 'values')
head(df)

df$group <- factor(df$group,levels = c("A","B","C","D"))
p<-ggplot(df,aes(group,values,color=group))+
  geom_half_violin(position = position_nudge(x = 0),side=1.5,size=1.2)+
  stat_boxplot(geom = "errorbar", width=0.1, size=1.2)+
  geom_boxplot(position="dodge",width=0.8,size=1.2)+
  geom_signif(comparisons = list(c("A","B"),
                                 c("A","D")),
              map_signif_level = T,
              test = t.test,
              y_position = c(24,26),
              tip_length = c(c(0.7,0.3),
                             c(0.7,0.2)),
              size=1,color="#007fbd")+
  geom_jitter(alpha=0.3,width = 0.3,size=3)+
  theme_bw()+
  theme(legend.position = 'none',
        panel.grid = element_blank(),
        axis.text.x = element_text(angle = 45,vjust = 1,hjust = 1,size = 12),
        axis.text.y = element_text(size = 12))+
  scale_y_continuous(limits = c(0,28))+
  scale_color_manual(values=c("#3be8b0","#1aafd0","#6a67ce","#fc636b"))
p
