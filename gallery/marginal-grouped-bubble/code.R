
library(ggplot2)
library(reshape2)
library(stringr)
library(aplot)

data <- read.table("data.txt", header = 1, check.names = F, sep = "\t")
df <- melt(data)
df$sample <- factor(df$sample, levels = data$sample)
df$group <- str_sub(df$variable, 1, 1)

p1 <- ggplot(df, aes(variable, sample))+
  geom_point(aes(fill = group, size = value), shape = 21, color = "black")+
  scale_size_continuous(range = c(2, 15), guide = "none")+
  guides(fill=guide_legend(override.aes = list(size=6,alpha=1)))+
  theme_bw()+
  theme(axis.text = element_text(size = 10, color = "black"))+
  labs(fill = NULL, x = NULL, y = NULL)+
  scale_fill_manual(values = c("#e64b50", "#dbc65d"))
p1

df1 <- aggregate(value ~ variable, df, sum)
df1$group <- str_sub(df1$variable, 1, 1)
df2 <- aggregate(value ~ sample, df, sum)
p2 <- ggplot(df1, aes(variable, value))+
  geom_col(aes(fill = group))+
  geom_text(aes(y = value-20, label = value))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = "none",
        axis.text.x = element_blank(),
        axis.text.y = element_text(size = 10, color = "black", vjust = 0),
        axis.title.y = element_text(size = 12, color = "black"),
        axis.ticks.x = element_blank())+
  labs(x = NULL, y = "number of x")+
  scale_y_continuous(expand = c(0,0))+
  scale_fill_manual(values = c("#e64b50", "#dbc65d"))
p2
p3 <- ggplot(df2, aes(sample, value))+
  geom_col(fill = "#56c1ab")+
  geom_text(aes(y = value-30, label = value))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = "none",
        axis.text.y = element_blank(),
        axis.text.x = element_text(size = 10, color = "black", vjust = 0, angle = 270),
        axis.title.x = element_text(size = 12, color = "black"),
        axis.ticks.y = element_blank())+
  labs(x = NULL, y = "number of y")+
  scale_y_continuous(expand = c(0,0))+
  coord_flip()
p3

p1%>%insert_top(p2, height = 0.3) %>%
  insert_right(p3, width = 0.3)
