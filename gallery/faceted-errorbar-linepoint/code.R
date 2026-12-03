
library(ggplot2)
library(ggpubr)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")
df$group <- factor(df$group, levels = c("A", "B", "C"))
df$G <- factor(df$G, levels = c("group1", "group2", "group3"))

data <- aggregate(value ~ group+G+facet, df, function(x) c(mean = mean(x), sd = sd(x)))
data$mean <- data$value[,1]
data$sd <- data$value[,2]

p1 <- ggplot(data, aes(group, mean))+
  geom_point(aes(color = G, shape = G), size = 3)+
  geom_line(aes(color = G, group = G), linewidth = 0.8)+
  geom_errorbar(aes(ymin=mean-sd,ymax=mean+sd, color = G), linewidth = 0.8, width = 0.08)+
  facet_wrap(~facet, nrow = 2)+
  scale_shape_manual(values = c(15, 16, 17))+
  scale_y_continuous(limits = c(0,190))+
  labs(x= NULL, y= "Absolute quantity value", color = NULL, shape = NULL)+
  theme_bw()+
  theme(panel.grid = element_blank())+
  scale_color_manual(values = c("#fcd000","#ff3c41","#00a78e"))+
  geom_signif(comparisons = list(c("A","B"),
                                 c("B","C"),
                                 c("A","C")),
              map_signif_level = T,
              test = "t.test",
              textsize = 4,
              y_position = c(155,165,175),
              tip_length = c(0,0,0),
              size=0.8,color="black")
p1

p2 <- p1+coord_flip()+
  theme(legend.position = "none")
p2

cowplot::plot_grid(p2,p1,ncol = 2,
                   rel_widths = c(0.72, 1))
