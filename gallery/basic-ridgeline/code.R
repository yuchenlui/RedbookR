library(ggplot2)
library(ggridges)
library(reshape)
library(ggprism)

df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE)
df1 <- melt(df)

p1 <- ggplot(df1, aes(x = value, y = variable, fill = variable)) +
  geom_density_ridges(stat = "density_ridges") +
  theme_prism(palette = "candy_bright",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8)+
  scale_fill_prism(palette = "candy_bright")+
  theme(legend.position = "none",
        axis.line.y = element_blank(),
        axis.ticks.y = element_blank())+
  scale_y_discrete(expand = c(0.05, 0))
p1

p2 <- ggplot(df1, aes(x = value, y = variable, fill = variable)) +
  geom_density_ridges(stat="binline", bins=40) +
  theme_prism(palette = "candy_bright",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8)+
  scale_fill_prism(palette = "candy_bright")+
  theme(legend.position = "none",
        axis.line.y = element_blank(),
        axis.ticks.y = element_blank())+
  scale_y_discrete(expand = c(0.05, 0))
p2

cowplot::plot_grid(p1, p2, ncol = 2)
