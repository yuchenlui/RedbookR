
library(ggplot2)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")
df$X <- factor(df$X, levels = c("A", "B", "C", "D", "E"))

ggplot(df, aes(X, value, fill = Group))+
  stat_boxplot(width=0.3,
               geom = "errorbar",linewidth = 0.8,
               position = position_dodge(0.5))+
  geom_boxplot(position = position_dodge(0.5))+
  scale_fill_manual(values = c("#bb1e10","#f67828","#237f52"))+
  labs(x = NULL, y = NULL)+
  theme_bw()+
  theme(axis.text = element_text(size=12),
        axis.title = element_text(size=15),
        legend.title = element_text(color = 'red',size=15),
        legend.text = element_text(color = 'black',size=10))->p1
p1

ggplot()+
  stat_boxplot(data = df[df$Group == "group1",],
               aes(X, value),
               geom = "errorbar", width=0.2, linewidth = 0.8)+
  geom_boxplot(data = df[df$Group == "group1",],
               aes(X, value, fill = Group), width = 0.5)+
  stat_boxplot(data = df[df$Group == "group2",],
               aes(X, value),
               geom = "errorbar", width=0.2, linewidth = 0.8)+
  geom_boxplot(data = df[df$Group == "group2",],
               aes(X, value, fill = Group), width = 0.5)+
  stat_boxplot(data = df[df$Group == "group3",],
               aes(X, value),
               geom = "errorbar", width=0.2, linewidth = 0.8)+
  geom_boxplot(data = df[df$Group == "group3",],
               aes(X, value, fill = Group), width = 0.5)+
  scale_fill_manual(values = c("#bb1e10","#f67828","#237f52"))+
  labs(x = NULL, y = NULL)+
  theme_bw()+
  theme(axis.text = element_text(size=12),
        axis.title = element_text(size=15),
        legend.title = element_text(color = 'red',size=15),
        legend.text = element_text(color = 'black',size=10))->p2
p2

library(patchwork)
p1+p2+
  plot_layout(guides = 'collect')
