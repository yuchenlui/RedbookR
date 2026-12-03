
library(vegan)
library(dplyr)
library(ggcor)
library(ggplot2)
library(ComplexHeatmap)

df <- read.table("otu.txt",header = 1,row.names = 1,check.names = F,sep = "\t")
df <-data.frame(t(df))
df <- df[c(1,3,4,2,8,10,6,9,7,11,5,12),]
env <- read.table("env.txt",sep="\t",header = T,row.names = 1,check.names = F)

p <- quickcor(env,
              type = "upper",
              method = "pearson",
              show.diag = T) +
  geom_square()+
  scale_fill_gradient2( high = '#fe6263', mid = 'white',low = '#7caaff')
p
df_mantel <- mantel_test(df, env,
                         mantel.fun = 'mantel',
                         spec.dist.method = 'bray',
                         env.dist.method = 'euclidean',
                         spec.select = list("Yield components" = 1:4,
                                            "Wheat growth indicators" = 5:8,
                                            "Yield" = 9:12))
df_mantel <- df_mantel %>%
  mutate(df_r = cut(r, breaks = c(-Inf, 0.25, 0.5, Inf),
                labels = c("< 0.25", "0.25 - 0.5", ">= 0.5")),
         df_p = cut(p.value, breaks = c(-Inf, 0.01, 0.05, Inf),
                    labels = c("< 0.01", "0.01 - 0.05", ">= 0.05")))
df_mantel$linetype <- ifelse(df_mantel$p.value>=0.05,2,1)
df_mantel$linetype <- factor(df_mantel$linetype,levels = c("1","2"))
quickcor(env, type = "upper",method = "pearson",show.diag = T,cor.test = T) +
  geom_square()+
  scale_fill_gradient2( high = '#fe6263', mid = 'white',low = '#7caaff')+
  geom_square() +
  geom_mark(r = NA,sig.thres = 0.05, size = 6, color = "black")+
  # State the namespace explicitly: ComplexHeatmap also exports anno_link().
  ggcor::anno_link(df_mantel, aes(color = df_p,
                           size = df_r,
                           linetype = linetype),
            label.size = 4,
            label.fontface = 1,
            nudge_x =0.2)+
  scale_size_manual(values = c(0.8, 1.4, 2))+
  scale_color_manual(values = c("#ffa83a","#dc4fff","#cacdd2"))+
  scale_linetype_manual(values = c(1,2))+
  guides(fill = guide_colorbar(title = "Pearson's r", order = 1),
         size = guide_legend(title = "Mantel's r",order = 2),
         color = guide_legend(title = "p-value", order = 3),
         linetype = "none")
