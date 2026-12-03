
library(ggplot2)
library(ggpointdensity)
library(viridis)
library(ggpmisc)
library(ggpubr)

df1 <- read.table(file="data1.txt",sep="\t",header=T,check.names=FALSE)
df2 <- read.table(file="data2.txt",sep="\t",header=T,check.names=FALSE)

ggplot(df1, aes(x, y))+
  geom_point()
ggplot(df2, aes(x, y))+
  geom_point()

ggplot(df1, aes(x, y)) +
  geom_pointdensity() +
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = c(0.15,0.75),
        axis.text = element_text(size = 10))+
  labs(x=NULL, y=NULL)+
  scale_color_viridis(option = "turbo")->p1
p1

ggplot(df2, aes(x, y)) +
  geom_pointdensity() +
  geom_smooth(method = "lm",
              formula = y ~ x,
              linewidth = 1,
              linetype=1, color = "#ffcb00")+
  stat_cor(method = "pearson",label.x = 60, label.y = 20,size=4)+
  stat_poly_eq(formula = y ~ x, aes(label = paste(after_stat(eq.label),
                                             sep = "~~~")), parse = TRUE,
               label.x = 0.88, label.y = 0.22,size=4)+
  annotate("text", x = 68 , y = 32,label = "N = 2900", size= 4)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = c(0.12,0.78),
        axis.text = element_text(size = 10))+
  labs(x=NULL, y=NULL)+
  scale_color_viridis(option = "turbo")+
  scale_y_continuous(expand = c(0,0))+
  scale_x_continuous(expand = c(0,0))->p2
p2

library(patchwork)
p1+p2+
  plot_annotation(
    tag_levels = c('A', '1'), tag_prefix = 'Fig. ', tag_sep = '.',) +
  theme(plot.tag.position = c(0, 0.98),
        plot.tag = element_text(size = 15, hjust = 0, vjust = 0, color="black"))
