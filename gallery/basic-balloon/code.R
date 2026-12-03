
library(ggpubr)
df <- read.table(file="Genus.txt",sep="\t",header=T,check.names=FALSE,row.names = 1)

head(df)

ggballoonplot(df)

color=c("blue", "white", "red")
ggballoonplot(df,
              fill = "value",
              ggtheme = theme_bw(),
              size = "value",
              color = "grey",
              shape = 22,
              show.label = F)+
  scale_fill_viridis_c(option = "C")+
  guides(size = FALSE)+
  scale_fill_gradientn(colors = color)

library(reshape2)
library(ggplot2)
library(RColorBrewer)
library(grid)
library(scales)
df$Tax=rownames(df)
df1=melt(df)
colnames(df1)=c("Tax","Samples","value")
col <- colorRampPalette(brewer.pal(12,"Paired"))(11)
ggplot()+
  geom_point(df1,mapping = aes(x = Samples, y = Tax, size = value, fill=Samples),shape=21)+
  scale_fill_manual(values = col)+
  scale_size_continuous(range = c(0, 10))+
  theme(panel.background = element_blank(),
        legend.key = element_blank(),
        axis.text = element_text(color = "black",size = 10),
        panel.grid.major = element_line(color = "gray"),
        panel.border = element_rect(color="black",fill=NA))+
  labs(x=NULL,y=NULL)
color <- colorRampPalette(brewer.pal(11,"BrBG"))(30)
grid.raster(alpha(color, 0.1),
            width = unit(1, "npc"),
            height = unit(1,"npc"),
            interpolate = T)
