
library (reshape2)
library(ggplot2)
library(plyr)
library(ggtree)
library(vegan)
library(ape)
library( RColorBrewer)
library(aplot)

df1 <- read.table(file="Genus.txt",sep="\t",header=T,check.names=FALSE)
head(df1)
data<-aggregate(E ~ Tax,data=df1,sum)
colnames(data)[2]<-"example"
for (i in colnames(df1)[2:length(colnames(df1))]){
  data1<-aggregate(df1[,i]~Tax,data=df1,sum)
  colnames(data1)[2]<-i
  data<-merge(data,data1,by="Tax")
  }
df2<-data[,-2]
rownames(df2)=df2$Tax
df3=df2[,-1]

df3$rowsum <- apply(df3,1,sum)
df4 <- df3[order (df3$rowsum,decreasing=TRUE),]
df5 = df4[,-6]
df6 <- apply(df5,2,function(x) x/sum(x))
df7 <-  df6[1:10,]
df8 <- 1-apply(df7, 2, sum)
df9 <- rbind(df7,df8)
row.names(df9)[11]="Others"
write.table (df9, file ="genus_x.csv",sep =",", quote =FALSE)
df_genus <- melt(df9)
names(df_genus)[1:2] <- c("Taxonomy","sample")
col <-colorRampPalette(brewer.pal(12,"Paired"))(11)
p1<-ggplot(df_genus, aes( x = sample,y=100 * value,fill = Taxonomy))+
  geom_col(position = 'stack',width = 0.8)+
  scale_y_continuous(expand = c(0,0))+
  labs(x=NULL,y="Relative Abundance(%)",
       fill="Taxonomy")+
  guides(fill=guide_legend(keywidth = 1, keyheight = 1)) +
  coord_flip()+
  theme(panel.grid = element_blank(),
        panel.background = element_blank())+
  scale_fill_manual(values = col)
p1

data2 <- df3[-6]
df_dist <- vegdist(t(data2),method = 'bray')
df_hc <- hclust(df_dist,method="average")
plot(as.dendrogram(df_hc),type="rectangle",horiz=T)
df_tree <- as.phylo(df_hc)
gro <- list(group1=c("A","E"),
            group2=c("C","D"),
            group3=c("B"))
tree<-groupOTU(df_tree,gro)
p2 <- ggtree(tree,size=1.2)+
  geom_tiplab(aes(color=group),size=5,align = F,
              offset = 0.008,show.legend = F)+
  geom_tippoint(aes(shape=group,color=group),
              show.legend = T,
              size=4)
p2

p1 <- p1+theme(axis.text.y = element_text(color = "black",size=12))
col2 <-colorRampPalette(brewer.pal(9,"Set1"))(3)
p3 <- ggtree(tree,size=1)+
  geom_tippoint(aes(shape=group,color=group),
                show.legend = T,
                size=4)+
  scale_color_manual(values = col2)
p <- p1%>%insert_left(p3,width = 0.3)
p
