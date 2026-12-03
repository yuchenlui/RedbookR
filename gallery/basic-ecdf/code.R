
library(ggplot2)
library(tidyverse)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")
head(df)

df %>% filter(group=="group1") %>%
  ggplot(aes(x=value)) +
  stat_ecdf(linewidth=1)

df %>%
  ggplot(aes(x=value,col=group)) +
  stat_ecdf(linewidth=0.6)+
  scale_color_manual(values = c("#00b2a9","#a626aa","#6639b7","#aea400","#ff6319"))+
  labs(title = "ECDF plot")+
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = c(0.9,0.3),
        plot.title = element_text(hjust = 0.5),
        axis.text = element_text(size = 10),
        axis.title = element_text(size=14, color = "black"))
