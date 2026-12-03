
library(ggplot2)
library(psych)
library(reshape2)
library(dplyr)
library(agricolae)

df3 <- as.data.frame(t(read.table("data_内层.txt", sep="\t", header=T, check.names=F,row.names = 1)))
df3$sample <- rownames(df3)
group <- read.table("group.txt", sep="\t", header=T, check.names=F)
df3 <- merge(df3,group,by="sample")
rownames(df3) <- df3$sample
df3 <- df3[-1]
df4 <- melt(df3, id.vars = c("group"))
variance<-aov(Ni ~ group, data=df3)
MC <- LSD.test(variance,"group", p.adj="none")
GB<- group_by(df3,group)
sg<- MC$groups
sg$group <- rownames(sg)
colnames(sg)[2] <- "Ni_label"
for (i in colnames(df3[2:12])) {
  variance<-aov(df3[,i] ~ group, data=df3)
  MC <- LSD.test(variance,"group", p.adj="none")
  data <- MC$groups
  data$group <- rownames(data)
  colnames(data)[1:2]<-c(i,paste0(i,"_label"))
  sg<-merge(sg,data,by="group")
}
df_label <- sg[c(1,3,5,7,9,11,13,15,17,19,21,23,25)]
df_data <- sg[c(1,2,4,6,8,10,12,14,16,18,20,22,24)]
rownames(df_data) <- df_data$group
df_data2 <- as.data.frame(lapply(df_data[2:13], function(x) (x - min(x)) / (max(x) - min(x))))
df_data2$group <- df_data$group
df_label2 <- melt(df_label, id.vars = c("group"))
df_data3 <- melt(df_data2, id.vars = c("group"))
df_data3$x <- rep(c(1:5,7:13),each=5)
df_label2$x <- rep(c(1:5,7:13),each=5)
df_data3$y <- rep(c(1:5),times=12)
df_label2$y <- rep(c(1:5),times=12)
number_of_bar <- 15
angle <-  90 - 360 * (df_label2$x-0.5) /(number_of_bar)
df_label2$angle<-ifelse(angle < -90, angle+180, angle)

ggplot()+
  geom_tile(data=df_data3,aes(x,y,fill=value),
            color="grey",linewidth=0.6)+
  scale_fill_gradientn(limit = c(0, 1), colors = c('white', '#fd5c63'))+
  geom_text(data=df_label2,aes(x,y,label = value,angle=angle))+
  coord_polar()+
  theme_void()+
  theme(panel.grid = element_blank(),
        axis.text.x=element_text(size = 11, color = "black"),
        legend.position = "top")+
  labs(x=NULL,y=NULL,fill="Normalize")+
  scale_x_continuous(limits = c(0,15),
                     breaks = c(1,2,3,4,5,7,8,9,10,11,12,13),
                     labels = c("Ni","Pb","Cr","Cd","As","Cu","Zn",
                                "Mo","Mn","Fe","B","S"))+
  scale_y_continuous(limits = c(-1.5,8.5))+
  annotate("rect", xmin = 0.5, xmax = 5.5, ymin = 0.1, ymax = 0.4, fill="#00c4ff")+
  annotate("rect", xmin = 6.5, xmax = 13.5, ymin = 0.1, ymax = 0.4, fill="#11862f")+
  annotate("text", x = 14 , y = 1, label = "AK", size=3.5, color = "black",angle=30)+
  annotate("text", x = 13.9 , y = 2, label = "BK", size=3.5, color = "black",angle=30)+
  annotate("text", x = 13.8 , y = 3, label = "CK", size=3.5, color = "black",angle=30)+
  annotate("text", x = 13.8 , y = 4, label = "DK", size=3.5, color = "black",angle=30)+
  annotate("text", x = 13.8 , y = 5, label = "EK", size=3.5, color = "black",angle=30)->p1
p1

df1 <- read.table("data1_外层.txt", sep="\t", header=T, check.names=F)
df2 <- read.table("data2_外层.txt", sep="\t", header=T, check.names=F)
data <- merge(df1,df2,by="sample")
rownames(data) <- data$sample
data <- data[-1]
cor<- corr.test(data, method="pearson",adjust="BH")
r.cor<-data.frame(cor$r)[1:12,13:14]
p.cor<-data.frame(cor$p)[1:12,13:14]
r.cor$G <- rownames(r.cor)
df_r <- melt(r.cor, id.vars = c("G"),
             measure.vars = c("groupA","groupB"))
df_r$G <- factor(df_r$G,levels = c("Ni","Pb","Cr","Cd","As","Cu","Zn",
                                   "Mo","Mn","Fe","B","S"))
p.cor$G <- rownames(p.cor)
df_p <- melt(p.cor, id.vars = c("G"),
             measure.vars = c("groupA","groupB"))
df_p$sg <- ifelse(df_p$value>=0.05, "", ifelse(df_p$value<0.05&df_p$value>0.01,"*",
                                               ifelse(df_p$value<=0.01&df_p$value>0.001,"**","***")))
df_r$x <- c(1:5,7:13)
df_p$x <- c(1:5,7:13)
df_r$y <- rep(c(7:8),each=12)
df_p$y <- rep(c(7:8),each=12)
number_of_bar <- 15
angle <-  180 - 360 * (df_p$x-0.5) /(number_of_bar)
df_p$angle<-ifelse(angle < -90, angle+180, angle)

ggplot()+
  geom_tile(data=df_r,aes(x,y,fill=value),
            color="grey",linewidth=0.6)+
  scale_fill_gradientn(limit = c(-1, 1), colors = c('#0099cc', 'white', '#ff9933'))+
  geom_text(data=df_p,aes(x,y,label = sg,angle=angle))+
  coord_polar()+
  theme_void()+
  theme(panel.grid = element_blank(),
        axis.text.x=element_text(size = 11, color = "black"),
        legend.position = "top")+
  labs(x=NULL,y=NULL,fill="Pearson r")+
  scale_x_continuous(limits = c(0,15),
                     breaks = c(1,2,3,4,5,7,8,9,10,11,12,13),
                     labels = c("Ni","Pb","Cr","Cd","As","Cu","Zn",
                                "Mo","Mn","Fe","B","S"))+
  scale_y_continuous(limits = c(-1.5,8.5))+
  annotate("text", x = 13.8 , y = 7, label = "groupA", size=3, color = "black",angle=30)+
  annotate("text", x = 13.8 , y = 8, label = "groupB", size=3, color = "black",angle=30)->p2
p2

library(patchwork)
p1+p2+
  plot_layout(guides = 'collect')

ggplot()+
  geom_tile(data=df_data3,aes(x,group,fill=value),
            color="grey",linewidth=0.6)+
  scale_fill_gradientn(limit = c(0, 1), colors = c('white', '#fd5c63'))+
  geom_text(data=df_label2,aes(x,group,label = value))+
  theme_void()+
  theme(panel.grid = element_blank(),
        axis.text.x=element_text(size = 11, color = "black"),
        legend.position = "top")+
  labs(x=NULL,y=NULL,fill="Normalize")+
  scale_x_continuous(limits = c(0,15),
                     breaks = c(1,2,3,4,5,7,8,9,10,11,12,13),
                     labels = c("Ni","Pb","Cr","Cd","As","Cu","Zn",
                                "Mo","Mn","Fe","B","S"))+
  annotate("rect", xmin = 0.5, xmax = 5.5, ymin = 0.1, ymax = 0.4, fill="#00c4ff")+
  annotate("rect", xmin = 6.5, xmax = 13.5, ymin = 0.1, ymax = 0.4, fill="#11862f")+
  annotate("text", x = 13.8 , y = 1, label = "AK", size=3.5, color = "black")+
  annotate("text", x = 13.8 , y = 2, label = "BK", size=3.5, color = "black")+
  annotate("text", x = 13.8 , y = 3, label = "CK", size=3.5, color = "black")+
  annotate("text", x = 13.8 , y = 4, label = "DK", size=3.5, color = "black")+
  annotate("text", x = 13.8 , y = 5, label = "EK", size=3.5, color = "black")->p3
p3
ggplot()+
  geom_tile(data=df_r,aes(x,variable,fill=value),
            color="grey",linewidth=0.6)+
  scale_fill_gradientn(limit = c(-1, 1), colors = c('#0099cc', 'white', '#ff9933'))+
  geom_text(data=df_p,aes(x,variable,label = sg))+
  theme_void()+
  theme(panel.grid = element_blank(),
        legend.position = "top")+
  labs(x=NULL,y=NULL,fill="Pearson r")+
  scale_x_continuous(limits = c(0,15),
                     breaks = c(1,2,3,4,5,7,8,9,10,11,12,13),
                     labels = c("Ni","Pb","Cr","Cd","As","Cu","Zn",
                                "Mo","Mn","Fe","B","S"))+
  annotate("text", x = 14 , y = 1, label = "groupA", size=3.5, color = "black")+
  annotate("text", x = 14 , y = 2, label = "groupB", size=3.5, color = "black")->p4
p4

library(aplot)
p3 %>% insert_top(p4, height = 0.4)
