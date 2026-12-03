
library(ggplot2)
library(dplyr)
library(gridExtra)
library(agricolae)

df <- read.table("data.txt",sep="\t",header = T, check.names = F)

df %>%
  group_by(group) %>%
  summarise(mean_value=mean(value)) %>%
  bind_cols(x=c(1:5))-> df1

variance<-aov(value ~ group, data=df)
variance
MC <- LSD.test(variance,"group", p.adj="none")
GB<- group_by(df,group)
error <- summarise(GB,sd(value,na.rm = T))
error2 <- merge(error ,MC$group,by.x="group",by.y = "row.names",all = F)

df2 <- data.frame(
  " "=c("HFD","PPP"),
  group1=c("-","0"),
  group2=c("-","0.25"),
  group3=c("+","0.5"),
  group4=c("+","0.75"),
  group5=c("+","1")
)
rownames(df2) <- df2$X.
df2 <- df2[-1]
p1 <- ggplot(df, aes(group, value))+
  geom_jitter(aes(fill = group), shape = 21, color = "black",
              width = 0.3, size = 3, alpha = 0.4)+
  geom_segment(data=df1,aes(x=x-0.2,xend=x+0.2,y=mean_value,yend=mean_value),
               color="grey20",linewidth=0.8)+
  stat_summary(color="grey10",fun.data = "mean_cl_normal",
               geom = "errorbar",
               width = 0.15,size=0.8) +
  geom_text(data=error2, aes(group, value+13,
                             label=groups, color = group), size = 6)+
  labs(x=NULL, y = "This is y-axis")+
  scale_fill_manual(values = c("#00b2a9","#a626aa","#6639b7","#aea400","#ff6319"))+
  scale_color_manual(values = c("#00b2a9","#a626aa","#6639b7","#aea400","#ff6319"))+
  theme_classic()+
  theme(legend.position = "none",
        axis.text.x = element_blank(),
        axis.line = element_line(linewidth = 0.8),
        axis.ticks = element_line(linewidth = 0.8),
        axis.ticks.x = element_blank(),
        axis.text.y = element_text(size=10, colour = "black"),
        axis.title = element_text(size=12, colour = "black"))
p1

table <- tableGrob(df2,theme=ttheme_minimal())

grid.arrange(p1,table, heights = c(2, 0.45))

pdf(file='test.pdf', height=4,width=4)
grid.arrange(p1,table, heights = c(2, 0.45))
dev.off()
