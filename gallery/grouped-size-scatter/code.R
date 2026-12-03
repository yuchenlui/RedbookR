
library(ggplot2)
library(rstatix)

df <- read.table("data.txt", header = 1, check.names = F)
df$group1 <- factor(df$group1, levels = c("One", "Two", "Three"))
df$group2 <- factor(df$group2, levels = c("1", "2", "3","4", "5", "6"))
df$group3 <- factor(df$group3, levels = c("A", "B"))

p <- df[df$group1 == "Two", ] %>%
  wilcox_test(Score ~ group3) %>%
  adjust_pvalue()
p

ggplot(df)+
  geom_point(aes(x = group2, y = Score,
                 color = group3, size = Count))+
  facet_grid(~group1,
             switch='x')+
  theme_bw()+
  theme(axis.text.x = element_blank(),
        axis.text.y = element_text(color = "black", size = 12),
        axis.title = element_text(color = "black", size = 14),
        axis.ticks.x = element_blank(),
        strip.background = element_blank(),
        strip.text = element_text(color = "black", size = 12),
        panel.grid = element_blank())+
  scale_size_continuous(range = c(2, 7), breaks = c(1,3,6))+
  scale_color_manual(values = c("#ff4e00","#01cd74"))+
  scale_y_continuous(breaks = c(0,1,2,3,4,5,6,7))+
  guides(color=guide_legend(override.aes = list(size=4,alpha=1)))+
  labs(x = NULL, color = NULL)+
  geom_segment(df[df$group1 == "Two", ], mapping = aes(x = 2, xend = 5, y = 7.5, yend = 7.5),
               color = "black", linewidth = 0.6)+
  geom_text(df[df$group1 == "Two", ], mapping = aes(x = 3.5, y = 8, label = 'p < 0.001'), size =4.5, color="black")
