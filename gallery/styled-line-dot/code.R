
library(ggplot2)
library(dplyr)

df <- read.table("data.txt",header = 1,check.names = F,sep="\t")
df$group <- factor(df$group,levels = c("all","WB","PL","IT","IR","AJ","IN","CH","CB","NG"))

ggplot(df,aes(sample,value,color=group,group=group))+
  geom_line(data = df[df$sample==1|df$sample==2|df$sample==3|
                        df$sample==4|df$sample==5,],linewidth=0.5)+
  geom_line(data = df[df$sample==5|df$sample==6.5|df$sample==8,],
            linewidth=0.5,linetype=2)+
  geom_point(data = df[df$sample==6.5|df$sample==8,],size=1.5)+
  scale_x_continuous(breaks = c(1,2,3,4,5,6.5,8), labels = c("PCA\n(J=1)","PCA\n(J=5)","PCA\n(J=10)",
                                                 "PCA\n(J=15)","PCA\n(J=20)","GRM\n(PCA SNPs)","GRM\n(PGS SNPs)"))+
  scale_y_continuous(breaks = seq(0, 1, len = 5),limits = c(0,1))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(color = "black", size = 11),
        axis.text.y = element_text(color = "black",size = 11),
        axis.title = element_text(color = "black",size = 15),
        legend.position = "right",
        legend.title = element_text(color = "black",size = 14),
        legend.text = element_text(color = "black",size = 12))+
  labs(x="Genetic distance from training data",
       y="UKBB: -cor("*r[i]^2~","~d[i]*")",
       color="ancestry")+
  scale_color_manual(values = c("#000000","#989898","#781a18","#029c6f",
                                "#55b4e4","#d174a8","#e19e09","#dd5b00",
                                "#8562bf","#2d50d9"))
