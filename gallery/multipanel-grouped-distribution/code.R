
library(ggplot2)
library(dplyr)
library(stringr)
library(ggpmisc)

df <- read.table("data.txt",sep="\t",header = T, check.names = F)

df$G <- str_sub(df$group, 6, 6)
df$G <- as.numeric(df$G)

df %>%
  group_by(group) %>%
  summarise(mean_value=mean(value)) %>%
  bind_cols(x=c(1:5))-> df1
p1 <- ggplot(df, aes(group, value))+
  geom_jitter(aes(fill = group), shape = 21, color = "black",
              width = 0.3, size = 3, alpha = 0.4)+
  geom_segment(data=df1,aes(x=x-0.2,xend=x+0.2,y=mean_value,yend=mean_value),
               color="grey20",linewidth=0.8)+
  stat_summary(color="grey10",fun.data = "mean_cl_normal",
               geom = "errorbar",
               width = 0.15,linewidth=0.8) +
  geom_smooth(aes(x = G, y = value),
              method = "lm", color = "#ee4f4f",
              level = 0.95,
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.2,linewidth = 1)+
  stat_poly_eq(formula = y ~ poly(x, 2, raw = TRUE),
               aes(x = G, y = value, label = paste(after_stat(eq.label),
                                 after_stat(adj.rr.label),
                                 sep = "~~~")),
               parse = TRUE,label.x = 0.05, label.y = 0.95,size=3.5,
               color = "black")+
  labs(x="This is x-axis", y = "This is y-axis")+
  scale_fill_manual(values = c("#00b2a9","#a626aa","#6639b7","#aea400","#ff6319"))+
  theme_bw()+
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.text.x = element_text(size = 10, angle = 45, vjust = 1, hjust = 1),
        axis.text.y = element_text(size = 10),
        axis.title = element_text(size=12, color = "black"))
p1

p2 <- ggplot(df, aes(group, value))+
  geom_boxplot(aes(color = group))+
  geom_jitter(aes(color = group), width = 0.3, size = 1.5)+
  geom_smooth(aes(x = G, y = value),
              method = "lm", color = "#ee4f4f",
              level = 0.95,
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.2,linewidth = 1)+
  stat_poly_eq(formula = y ~ poly(x, 2, raw = TRUE),
               aes(x = G, y = value, label = paste(after_stat(eq.label),
                                                   after_stat(adj.rr.label),
                                                   sep = "~~~")),
               parse = TRUE,label.x = 0.05, label.y = 0.95,size=3.5,
               color = "black")+
  labs(x="This is x-axis", y = "This is y-axis")+
  scale_color_manual(values = c("#00b2a9","#a626aa","#6639b7","#aea400","#ff6319"))+
  theme_bw()+
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.text.x = element_text(size = 10, angle = 45, vjust = 1, hjust = 1),
        axis.text.y = element_text(size = 10),
        axis.title = element_text(size=12, color = "black"))
p2

p3 <- ggplot(df, aes(group, value))+
  geom_violin(aes(fill = group),trim = FALSE)+
  geom_jitter(color = "black", fill = "white", shape = 21, width = 0.3, size = 2.5)+
  geom_smooth(aes(x = G, y = value),
              method = "lm", color = "#ee4f4f",
              level = 0.95,
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.2,linewidth = 1)+
  stat_poly_eq(formula = y ~ poly(x, 2, raw = TRUE),
               aes(x = G, y = value, label = paste(after_stat(eq.label),
                                                   after_stat(adj.rr.label),
                                                   sep = "~~~")),
               parse = TRUE,label.x = 0.05, label.y = 0.95,size=3.5,
               color = "black")+
  labs(x="This is x-axis", y = "This is y-axis")+
  scale_fill_manual(values = c("#00b2a9","#a626aa","#6639b7","#aea400","#ff6319"))+
  theme_bw()+
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.text.x = element_text(size = 10, angle = 45, vjust = 1, hjust = 1),
        axis.text.y = element_text(size = 10),
        axis.title = element_text(size=12, color = "black"))
p3

p4 <- ggplot(df, aes(group, value))+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.15,size=0.8)+
  geom_bar(aes(fill = group),stat="summary",fun=mean,position="dodge",size=0.5)+
  geom_jitter(fill = "white", color = "black", shape = 21, width = 0.3, size = 2.5)+
  geom_smooth(aes(x = G, y = value),
              method = "lm", color = "#ee4f4f",
              level = 0.95,
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.2,linewidth = 1)+
  stat_poly_eq(formula = y ~ poly(x, 2, raw = TRUE),
               aes(x = G, y = value, label = paste(after_stat(eq.label),
                                                   after_stat(adj.rr.label),
                                                   sep = "~~~")),
               parse = TRUE,label.x = 0.05, label.y = 0.95,size=3.5,
               color = "black")+
  labs(x="This is x-axis", y = "This is y-axis")+
  scale_fill_manual(values = c("#00b2a9","#a626aa","#6639b7","#aea400","#ff6319"))+
  scale_y_continuous(expand = c(0,0))+
  theme_bw()+
  theme(legend.position = "none",
        panel.grid = element_blank(),
        axis.text.x = element_text(size = 10, angle = 45, vjust = 1, hjust = 1),
        axis.text.y = element_text(size = 10),
        axis.title = element_text(size=12, color = "black"))
p4

library(patchwork)
(p1+p2)/(p3+p4)
