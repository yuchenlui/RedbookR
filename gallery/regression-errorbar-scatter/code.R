
library(ggplot2)
library(ggpubr)
library(ggpmisc)

df <- read.table("data.txt", header = 1, check.names = F)
X <- aggregate(X ~ group, df, function(x) c(mean = mean(x), sd = sd(x)))
Y <- aggregate(Y ~ group, df, function(x) c(mean = mean(x), sd = sd(x)))
size <- aggregate(size ~ group, df, function(x) c(mean = mean(x), sd = sd(x)))
X$X <- round(X$X, 2)
Y$Y <- round(Y$Y , 2)
size$size <- round(size$size , 2)
data <- data.frame(
  group=X$group,
  X=X$X[,1],
  X_error=X$X[,2],
  Y=Y$Y[,1],
  Y_error=Y$Y[,2],
  size=size$size[,1]
)

ggplot(data, aes(X, Y))+
  geom_errorbar(aes(xmin=X-X_error,xmax=X+X_error), linewidth = 0.8, width = 0)+
  geom_errorbar(aes(ymin=Y-Y_error,ymax=Y+Y_error), linewidth = 0.8, width = 0)+
  geom_point(aes(color = group, size = size))+
  geom_smooth(method = "lm", color="red", fill = "red", se=T,
              formula = y ~ x,
              linetype=1, alpha=0.2)+
  stat_poly_eq(formula = y ~ x,
               aes(label = paste(eq.label,after_stat(adj.rr.label),..p.value.label..,sep = "~~~~")), parse = TRUE,
               size=4.5, label.x = "left")+
  scale_size_continuous(range = c(3, 12))+
  guides(color=guide_legend(override.aes = list(size=5,alpha=1)),
         size = "none")+
  labs(x = "X_lab", y = "Y_lab", color = NULL)+
  theme_bw()+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='black',size=12),
        axis.title = element_text(color='black',size=14),
        legend.position = c(0.92,0.35))+
  scale_color_manual(values = c("#ff0000","#ffed00","#ff0092","#00b2a9",
                                "#00c7f2","#dc5034","#a626aa","green","blue"))
