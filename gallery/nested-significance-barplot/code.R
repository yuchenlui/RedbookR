
library(ggplot2)
library(agricolae)
library(ggpubr)
library(dplyr)
library(rstatix)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

variance<-aov(value1 ~ Group, data=df)
MC <- LSD.test(variance,"Group", p.adj="bonferroni")
data_sg1 <- MC$groups
data_sg1$Group <- rownames(data_sg1)

data_sig2 <- df %>%
  group_by(Group) %>%
  wilcox_test(value2 ~ Period) %>%
  adjust_pvalue() %>%
  add_significance("p.adj") %>%
  add_xy_position(x = "Group")

ggplot(df, aes(x = Group))+
  stat_summary(aes(y = value1), fun.data = 'mean_sd',
               geom = "errorbar", width = 0.15,size=0.6)+
  geom_bar(aes(y = value1), fill = "#33cc99", color="black",stat="summary",fun=mean,
           position="dodge",size=0.5,width = 0.8)+
  geom_text(data = data_sg1, aes(Group, value1+20, label = groups),olor = "black", size=6, fontface="bold")+
  stat_summary(aes(y = value2, fill = Period), fun.data = 'mean_sd',
               geom = "errorbar", width = 0.15,size=0.6,
               position = position_dodge(0.8))+
  geom_bar(aes(y = value2, fill = Period), color="black",stat="summary",
           fun=mean, position = position_dodge(0.8),size=0.5, width = 0.8)+
  stat_pvalue_manual(data_sig2,label = "p.adj.signif",
                     label.size = 6, linetype = 1,tip.length = 0,bracket.nudge.y=-6,bracket.size=0.6)+
  scale_fill_manual(values = c("#e95f5c","#ffc168"))+
  scale_y_continuous(expand = c(0,0), limits = c(0,190), breaks = seq(0,190,25))+
  labs(x=NULL,y="This is y-axis")+
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = "right",
        legend.background = element_blank(),
        axis.text = element_text(size=12),
        axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1),
        axis.title = element_text(size=15),
        legend.title = element_text(color = 'red',size=15),
        legend.text = element_text(color = 'black',size=11))
