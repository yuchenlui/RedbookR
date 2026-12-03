
library(ggplot2)
library(reshape2)
library(ggtree)
library(ape)
library(vegan)
library(aplot)
df <- read.table("data1.txt", check.names = F, header = 1)
df2 <- read.table("data2.txt", check.names = F, header = 1)

df1 <- melt(df)
df1$shape <- ifelse(df1$value > 0, "up", "down")

p1 <- ggplot(df1, aes(Gene, variable, size = value, fill = value, shape = shape))+
  geom_point(color = "black")+
  scale_shape_manual(values = c("up" = 24, "down" = 25))+
  scale_fill_gradient2(low = "blue", mid = "white", high = "red", midpoint = 0)+
  scale_size_continuous(range = c(0.5,4))+
  scale_y_discrete(position = "right")+
  labs(x = NULL, y = NULL)+
  guides(size = "none",
         shape=guide_legend(override.aes = list(size=3)))+
  theme_classic()+
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))
p1

df3 <- df
rownames(df3) <- df3$Gene
df3 <- df3[-1]
df_dist <- vegdist(t(df3),method = 'bray')
df_hc <- hclust(df_dist,method="average")
plot(as.dendrogram(df_hc),type="rectangle",horiz=T)
df_tree <- as.phylo(df_hc)
gro <- list(group1=c("A","E","F","H"),
            group2=c("B","C","D","G"))
tree<-groupOTU(df_tree, gro)
p2 <- ggtree(tree,aes(color=group),size=1,show.legend = F)+
  geom_tiplab(size=5,align = F,show.legend = F)
p2
p2 <- ggtree(tree,aes(color=group),size=0.8,show.legend = F)
p2
p1%>%insert_left(p2,width = 0.15)

p3 <- ggplot(df2, aes(Gene, Abundance))+
  geom_col()+
  scale_y_continuous(position = "right", breaks = c(0,10),
                     expand = c(0,0),limits = c(0,12))+
  theme_classic()+
  theme(axis.text.x = element_blank(),
        axis.text.y = element_text(vjust = 0),
        axis.title.y=element_text(size=8),
        axis.line.y = element_line(linewidth = 1, color = "black"),
        axis.line.x = element_line(linewidth = 1, color = "grey60"),
        axis.ticks = element_blank())+
  labs(x = NULL)
p3
p4 <- ggplot(df2, aes(Gene, Prevalence))+
  geom_col()+
  scale_y_continuous(position = "right", breaks = c(0,1),
                     expand = c(0,0),limits = c(0,1.2))+
  theme_classic()+
  theme(axis.text.x = element_blank(),
        axis.title.y=element_text(size=8),
        axis.text.y = element_text(vjust = 0),
        axis.line.y = element_line(linewidth = 1, color = "black"),
        axis.line.x = element_line(linewidth = 1, color = "grey60"),
        axis.ticks = element_blank())+
  labs(x = NULL)
p4

p1%>%insert_left(p2,width = 0.1) %>%
  insert_top(p3,height = 0.3) %>%
  insert_top(p4,height = 0.3)
