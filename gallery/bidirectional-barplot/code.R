
library(ggplot2)

df <- read.table("data.txt",header = T,sep='\t')
df$group <- factor(df$group,levels = c("HPRC.EAS","CPC"))
df$sample <- factor(df$sample,levels = c("OR4K2","OR4K1","GRPIN2","OR9G1","SULT1A3","OR4Q3",
                                         "PDPR","CYP2D6","PRAMEF18"))
df$value <- ifelse(df$group=="HPRC.EAS",-df$value,df$value)
col <- c("#f89f68","#4b84b3")
ggplot(df,aes(sample,value,fill=group))+
  geom_col(width = 0.8)+
  coord_flip()+
  scale_fill_manual(values = col)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(color = "black", size = 13),
        axis.text.y = element_text(color = "black",size = 14,face = "italic"),
        axis.title = element_text(color = "black",size = 16),
        legend.position = "top",
        legend.title = element_blank(),
        legend.text = element_text(color = "black",size = 15))+
  labs(x=NULL,y="CNV Frequency")+
  scale_y_continuous(breaks = seq(-1, 1, 0.5),
                     labels = as.character(abs(seq(-1, 1, 0.5))),
                     limits = c(-1, 1))
