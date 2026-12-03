
library(ggplot2)
library(reshape2)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

data <- melt(df)
data$group <- factor(data$group, levels = c("A","B","C","D"))
data$sample <- factor(data$sample, levels = rev(df$sample))

ggplot(data, aes(value, sample, fill = group))+
  geom_col()+
  facet_grid(~variable)+
  labs(fill=NULL, y = NULL, x = "This is X-axis!")+
  theme_bw()+
  theme(axis.text.y = element_text(size = 10, color = "black"),
        axis.text.x = element_text(size = 10, color = "black",
                                   angle = 270, vjust = 0.5, hjust = 0),
        strip.text = element_text(size = 12, color = "black"),
        legend.text = element_text(size = 12, color = "black"),
        axis.title.x = element_text(size = 14, color = "black"))+
  scale_fill_manual(values = c("#ff3c41","#fcd000","#47cf73","#0ebeff"),
                    guide=guide_legend(keywidth=1.5, keyheight=7))
