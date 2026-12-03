
library(ggtree)
library(ape)
library(vegan)
library(ggtreeExtra)
library(ggnewscale)
library(ggstar)
library(reshape2)
library(ggplot2)
OTU <- read.table("OTU.txt",check.names = F, row.names = 1, header = 1, sep = "\t")

df_dist <- vegdist(t(OTU),method = 'bray')
df_hc <- hclust(df_dist,method="average")
plot(as.dendrogram(df_hc),type="rectangle",horiz=T)
df_tree <- as.phylo(df_hc)
sample <- list(A=c("A_1","A_2","A_3","A_4","A_5","A_6","A_7","A_8"),
            B=c("B_1","B_2","B_3","B_4","B_5","B_6","B_7","B_8"),
            C=c("C_1","C_2","C_3","C_4","C_5","C_6","C_7","C_8"),
            D=c("D_1","D_2","D_3","D_4","D_5","D_6","D_7","D_8"),
            E=c("E_1","E_2","E_3","E_4","E_5","E_6","E_7","E_8"),
            F=c("F_1","F_2","F_3","F_4","F_5","F_6","F_7","F_8"),
            G=c("G_1","G_2","G_3","G_4","G_5","G_6","G_7","G_8"))
tree<-groupOTU(df_tree,sample)

ggtree(tree,size=0.8, layout="circular",
             ladderize=FALSE, branch.length="none", aes(col=group),show.legend = F)+
  geom_tiplab(aes(color=group),size=4,align = F,
              offset = 0.001,show.legend = F)

group <- read.table("sample.txt",check.names = F, row.names = 1, header = 1, sep = "\t")
group$sample <- rownames(group)

tax <- read.table("tax.txt",check.names = F, header = 1, sep = "\t")
OTU2 <- OTU
OTU2$OTU_id <- rownames(OTU2)
df <- merge(tax,OTU2,by="OTU_id")
data_Genus <- df[,c(7,9:64)]
data<-aggregate(A_1 ~ Genus,data=data_Genus,sum)
colnames(data)[2]<-"example"
for (i in colnames(data_Genus)[2:length(colnames(data_Genus))]){
  data1<-aggregate(data_Genus[,i]~Genus,data=data_Genus,sum)
  colnames(data1)[2]<-i
  data<-merge(data,data1,by="Genus")
}
df2<-data[,-2]
rownames(df2)=df2$Genus
df3=df2[,-1]

df3$rowsum <- apply(df3,1,sum)
df4 <- df3[order (df3$rowsum,decreasing=TRUE),]
df5 = df4[,-57]
df6 <- apply(df5,2,function(x) x/sum(x))
df7 <-  df6[1:10,]
df8 <- 1-apply(df7, 2, sum)
df9 <- rbind(df7,df8)
row.names(df9)[11]="Others"
df9 <- as.data.frame(df9)
df10 <- as.data.frame(t(df9))
df10$sample <- rownames(df10)

group <- merge(group,df10,by="sample")

data2 <- group[,c(1,4:11)]
data2 <- melt(data2)
data2$`Diet (detailed)` <- as.character(data2$variable)
data2$value <- as.character(data2$value)

data6 <- group[,c(1,15:25)]
data6 <- melt(data6)

ggtree(tree,size=0.8, layout="circular",
       ladderize=FALSE, branch.length="none", aes(col=group),show.legend = F)+
  geom_tiplab(aes(color=group),size=3,align = F,
              offset = 0.001,show.legend = F)+
  scale_color_manual(
    values=c("black", "#0ebeff", "#47cf73","#ae63e4",
             "#fcd000","#ff3c41","#b62b6e","#00b7c9"))+
  new_scale_fill() +
  geom_fruit(
    data=group,
    geom=geom_tile,
    mapping=aes(y=sample, fill=Diet),
    width = 0.4,
    offset=0.3
  )+
  scale_fill_manual(
    values=c("#00ff01", "#fecc32", "#ff0100"),
    guide=guide_legend(keywidth=1, keyheight=1, order=1))+
  new_scale_fill() +
  geom_fruit(
    data=data2,
    geom=geom_tile,
    mapping=aes(y=sample, x=`Diet (detailed)`, fill=value),
    color="grey80",
    pwidth=0.8,
    offset=0.05,
    axis.params=list(
      axis="x",
      text.angle=0,
      hjust=0.5,
      text.size = 4,
      line.alpha = 0
    )
  )+
  scale_fill_manual(
    values=c("#000000", "#a95401", "#ff8000","#ffff00"),
    guide=guide_legend(keywidth=1, keyheight=1, order=2),
    name="Diet (detailed)")+
  new_scale_fill() +
  geom_fruit(data=group,
             geom = geom_star,
             mapping = aes(y=sample,fill = Habitat),
             starshape = 13, color = NA,
             size = 5, starstroke = 0, pwidth = 2, offset = 0.2,
             grid.params=list(
               linetype=3,
               size=0.4
             ))+
  scale_fill_manual(
    values=c("#ff9901", "#01ccff", "#999601", "#663300"),
    guide=guide_legend(keywidth=1, keyheight=1, order=3)
  )+
  new_scale_fill() +
  geom_fruit(data=group,
             geom = geom_star,
             mapping = aes(y=sample,fill = `Captive-wild`),
             starshape = 13, color = NA,
             size = 5, starstroke = 0, pwidth = 2, offset = 0.2,
             grid.params=list(
               linetype=3,
               size=0.4
             ))+
  scale_fill_manual(
    values=c("#ff9901", "#0000ff", "#009900"),
    guide=guide_legend(keywidth=1, keyheight=1, order=4)
  )+
  new_scale_fill() +
  geom_fruit(data=group,
             geom = geom_star,
             mapping = aes(y=sample,fill = `Sample type`),
             starshape = 13, color = NA,
             size = 5, starstroke = 0, pwidth = 2, offset = 0.2,
             grid.params=list(
               linetype=3,
               size=0.4,
             ))+
  scale_fill_manual(
    values=c("#663300", "#cc9a00"),
    guide=guide_legend(keywidth=1, keyheight=1, order=5)
  )+
  new_scale_fill() +
  geom_fruit(
    data=data6,
    geom=geom_bar,
    mapping=aes(y=sample, x=value, fill=variable),
    pwidth=1,
    width = 0.6,
    offset = 0.1,
    stat="identity",
    orientation="y",
    axis.params = list(axis = "x",
                       text.size = 2,
                       vjust = 0.5,
                       hjust = 0,
                       text.angle = -90,
                       limits = c(0,1)),
    grid.params = list(linetype = 3)
  )+
  scale_fill_manual(
    values=c("#4078c0", "#6cc644", "#bd2c00","#c9510c", "#6e5494",
             "#fbbc05","#ec6400", "#d5df00", "#e30061","#009ee3",
             "#aca6a2"),
    guide=guide_legend(keywidth=1, keyheight=1, order=6),
    name = "Genus"
  )

pdf(file='test.pdf', height=10,width=12)
ggtree(tree,size=0.8, layout="circular",
       ladderize=FALSE, branch.length="none", aes(col=group),show.legend = F)+
  geom_tiplab(aes(color=group),size=3,align = F,
              offset = 0.001,show.legend = F)+
  scale_color_manual(
    values=c("black", "#0ebeff", "#47cf73","#ae63e4",
             "#fcd000","#ff3c41","#b62b6e","#00b7c9"))+
  new_scale_fill() +
  geom_fruit(
    data=group,
    geom=geom_tile,
    mapping=aes(y=sample, fill=Diet),
    width = 0.4,
    offset=0.3
  )+
  scale_fill_manual(
    values=c("#00ff01", "#fecc32", "#ff0100"),
    guide=guide_legend(keywidth=1, keyheight=1, order=1))+
  new_scale_fill() +
  geom_fruit(
    data=data2,
    geom=geom_tile,
    mapping=aes(y=sample, x=`Diet (detailed)`, fill=value),
    color="grey80",
    pwidth=0.8,
    offset=0.05,
    axis.params=list(
      axis="x",
      text.angle=0,
      hjust=0.5,
      text.size = 4,
      line.alpha = 0
    )
  )+
  scale_fill_manual(
    values=c("#000000", "#a95401", "#ff8000","#ffff00"),
    guide=guide_legend(keywidth=1, keyheight=1, order=2),
    name="Diet (detailed)")+
  new_scale_fill() +
  geom_fruit(data=group,
             geom = geom_star,
             mapping = aes(y=sample,fill = Habitat),
             starshape = 13, color = NA,
             size = 5, starstroke = 0, pwidth = 2, offset = 0.2,
             grid.params=list(
               linetype=3,
               size=0.4
             ))+
  scale_fill_manual(
    values=c("#ff9901", "#01ccff", "#999601", "#663300"),
    guide=guide_legend(keywidth=1, keyheight=1, order=3)
  )+
  new_scale_fill() +
  geom_fruit(data=group,
             geom = geom_star,
             mapping = aes(y=sample,fill = `Captive-wild`),
             starshape = 13, color = NA,
             size = 5, starstroke = 0, pwidth = 2, offset = 0.2,
             grid.params=list(
               linetype=3,
               size=0.4
             ))+
  scale_fill_manual(
    values=c("#ff9901", "#0000ff", "#009900"),
    guide=guide_legend(keywidth=1, keyheight=1, order=4)
  )+
  new_scale_fill() +
  geom_fruit(data=group,
             geom = geom_star,
             mapping = aes(y=sample,fill = `Sample type`),
             starshape = 13, color = NA,
             size = 5, starstroke = 0, pwidth = 2, offset = 0.2,
             grid.params=list(
               linetype=3,
               size=0.4,
             ))+
  scale_fill_manual(
    values=c("#663300", "#cc9a00"),
    guide=guide_legend(keywidth=1, keyheight=1, order=5)
  )+
  new_scale_fill() +
  geom_fruit(
    data=data6,
    geom=geom_bar,
    mapping=aes(y=sample, x=value, fill=variable),
    pwidth=1,
    width = 0.6,
    offset = 0.1,
    stat="identity",
    orientation="y",
    axis.params = list(axis = "x",
                       text.size = 2,
                       vjust = 0.5,
                       hjust = 0,
                       text.angle = -90,
                       limits = c(0,1)),
    grid.params = list(linetype = 3)
  )+
  scale_fill_manual(
    values=c("#4078c0", "#6cc644", "#bd2c00","#c9510c", "#6e5494",
             "#fbbc05","#ec6400", "#d5df00", "#e30061","#009ee3",
             "#aca6a2"),
    guide=guide_legend(keywidth=1, keyheight=1, order=6),
    name = "Genus"
  )
dev.off()
