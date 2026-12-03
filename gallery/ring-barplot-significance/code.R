
library(ggplot2)
library(dplyr)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

df$group3 <- ifelse(df$mean>0, "T", "F")
df$group3 <- factor(df$group3,levels = c("T","F"))

df$group1 <- factor(df$group1,levels = c("A","B","C","D","E","F","G","H","I","J"))
df$ID <- as.numeric(rownames(df))
number_of_bar <- nrow(df)
angle <-  90 - 360 * (df$ID-0.5) /(number_of_bar+4)
df$hjust<-ifelse(angle < -90, 1, 0)
df$angle<-ifelse(angle < -90, angle+180, angle)
df2 <- df %>%
  group_by(group1) %>%
  summarize(start=min(ID)+4, end=max(ID) - 4) %>%
  rowwise() %>%
  mutate(title=mean(c(start, end)))
df2$group1 <- factor(df2$group1,levels = c("A","B","C","D","E","F","G","H","I","J"))
df2$group2 <- c("G1","G1","G2","G2","G3","G4","G4","G5","G5","G6")
df3 <- df %>%
  group_by(group2) %>%
  summarize(start=min(ID)+4, end=max(ID) - 4) %>%
  rowwise() %>%
  mutate(title=mean(c(start, end)))
df3$group2 <- factor(df3$group2,levels = c("G1","G2","G3","G4","G5","G6"))

df_bg <- df %>%
  group_by(group1) %>%
  summarize(max = max(mean),min = min(mean))
df_bg2 <- df %>%
  group_by(group1) %>%
  summarize(max = max(ID),min = min(ID))
df_bg2$G <- rep(c("g","w"), times=2, len = 10)

ggplot(df)+
  geom_linerange(aes(xmin=0.5,xmax=35, y = -10),lty="solid", color = "grey80")+
  geom_linerange(aes(xmin=0.5,xmax=35, y = -5),lty="solid", color = "grey80")+
  geom_linerange(aes(xmin=0.5,xmax=35, y = 0),lty="solid", color = "black")+
  geom_linerange(aes(xmin=0.5,xmax=35, y = 5),lty="solid", color = "grey80")+
  geom_linerange(aes(xmin=0.5,xmax=35, y = 10),lty="solid", color = "grey80")+
  geom_text(x=0.1,y=-15,label="-15",color="black",size=3)+
  geom_text(x=0.1,y=-10,label="-10",color="black",size=3)+
  geom_text(x=0.1,y=-5,label="-5",color="black",size=3)+
  geom_text(x=0.1,y=0,label="0",color="black",size=3)+
  geom_text(x=0.1,y=5,label="5",color="black",size=3)+
  geom_text(x=0.1,y=10,label="10",color="black",size=3)+
  geom_text(x=0.1,y=15,label="15",color="black",size=3)+
  geom_rect(df_bg2,mapping=aes(xmin=min-0.5,xmax=max+0.5,ymin=-15,ymax=15,fill=G),alpha=0.5)+
  geom_col(aes(ID, mean, fill=group3), alpha = 0.6)+
  geom_errorbar(mapping=aes(x=ID,ymin=mean-sd,ymax=mean+sd),
                width=0.15,linewidth=0.2)+
  coord_polar(direction=1)+
  scale_y_continuous(limits = c(-23,38))+
  scale_x_continuous(limits = c(0,44))+
  scale_fill_manual(values = c("T"="red",
                               "F"="blue",
                               "g"="grey90",
                               "w"="white"))+
  theme_void()+
  theme(legend.position = 'none')+
  geom_text(aes(x=ID, y=17, label=sig,
                         hjust=hjust,color=group2),
            fontface="bold", size=4,
            angle= df$angle, inherit.aes = F)+
  geom_text(aes(x=ID, y=20, label=sample,
                          hjust=hjust,color=group2),
            fontface="bold", size=3,
            angle= df$angle, inherit.aes = F)+
  geom_text(data=df2, aes(x = title, y = 30, label=group1,color=group2),
            hjust=c(1,1,1,1,1,0,0,0,0,0), size=4.5,
            angle=c(340,310,0,0,0,0,-20,0,0,0),
            fontface="bold", inherit.aes = F)+
  geom_text(data=df3, aes(x = title, y = 36, label=group2,color=group2),
            size=5.5,  angle=c(330,0,0,0,0,0),
            fontface="bold", inherit.aes = F)+
  scale_color_manual(values = c("#4fbb98","#f46024","#dd6ab0","#aea400","#00ad45","#00aee6"))
