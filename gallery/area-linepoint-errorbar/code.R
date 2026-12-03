
library(ggplot2)
library(aplot)
library(magrittr)
df <- read.table("data.txt", header = 1, sep = "\t", check.names = F)
df$group <- factor(df$group, levels = c("group1","group2","group3","group4","group5",
                                            "group6","group7","group8","group9","group10",
                                            "group11","group12","group13","group14","group15"))
head(df)

data <- aggregate(value ~ group, df, function(x) c(mean = mean(x), sd = sd(x)))
data$mean <- data$value[,1]
data$sd <- data$value[,2]
data$group <- factor(data$group, levels = c("group1","group2","group3","group4","group5",
                                            "group6","group7","group8","group9","group10",
                                            "group11","group12","group13","group14","group15"))
data$X <- 1:15

data2 <- data[1:5,c(1,3,5)]
data3 <- data[6:15,c(1,3,5)]
r1 <- data.frame(
  group="X",
  mean=-51,
  X=0
)
r2 <- data.frame(
  group="X",
  mean=0,
  X=6
)
r3 <- data.frame(
  group="X",
  mean=54,
  X=15.5
)
data2 <- rbind(data2,r1,r2)
data3 <- rbind(data3,r3)

p1 <- ggplot(data, aes(X, mean))+
  geom_line(color="#6a67ce")+
  geom_errorbar(aes(ymin=mean-sd,ymax=mean+sd), linewidth = 0.4, width = 0.1)+
  geom_point(color = "black", size = 2, shape = 15)+
  scale_x_continuous(limits = c(0,15.5), breaks = c(1:15), expand = c(0,0),
                     labels = data$group)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(color = "black", size = 10),
        axis.text.y = element_blank(),
        axis.ticks.y = element_blank())+
  labs(x=NULL,y=NULL)+
  coord_flip()
p1
p2 <- ggplot(data, aes(X, mean))+
  geom_errorbar(aes(ymin=mean-sd,ymax=mean+sd), linewidth = 0.4, width = 0.1)+
  geom_point(color = "black", size = 2, shape = 15)+
  scale_x_continuous(limits = c(0,15.5), breaks = c(1:15), expand = c(0,0),
                     labels = data$group)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(color = "black", size = 10),
        axis.text.y = element_blank(),
        axis.ticks.y = element_blank())+
  labs(x=NULL,y=NULL)+
  coord_flip()
p2
p3 <- ggplot(data, aes(X, mean))+
  geom_area(data2, mapping=aes(X, mean), fill="#ff0b00", alpha = 0.5)+
  geom_area(data3, mapping=aes(X, mean), fill="#00c4ff", alpha = 0.5)+
  geom_errorbar(aes(ymin=mean-sd,ymax=mean+sd), linewidth = 0.4, width = 0.1)+
  geom_point(color = "black", size = 2, shape = 15)+
  scale_x_continuous(limits = c(0,15.5), breaks = c(1:15), expand = c(0,0),
                     labels = data$group)+
  geom_hline(yintercept = 0, linetype = 1, color = "red",linewidth=0.4)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(color = "black", size = 10),
        axis.text.y = element_text(color = "black", size = 10))+
  labs(x=NULL,y=NULL)+
  coord_flip()
p3

p1%>%insert_left(p2,width = 1) %>%
  insert_left(p3,width = 1)
