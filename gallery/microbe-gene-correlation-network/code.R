
library(igraph)
library(Hmisc)
library(psych)
library(dplyr)
library(tidyr)

mic <- read.table("Genus.txt", sep="\t", header=T, check.names=F,row.names = 1)
gene <- read.table("gene.txt", sep="\t", header=T, check.names=F,row.names = 1)
group <- read.table("group.txt", sep="\t", header=T, check.names=F)
mic <- as.data.frame(t(mic))
mic$sample <- rownames(mic)
gene$sample <- rownames(gene)
df <- merge(mic, gene, by = "sample")
rownames(df) <- df$sample
df <- df[-1]
head(df)

data<-as.matrix(df)

cor<- corr.test(data, method="spearman",adjust="BH")

r.cor<-data.frame(cor$r)[1:11,12:23]
p.cor<-data.frame(cor$p)[1:11,12:23]

write.csv(r.cor,file='cor_r.csv')
write.csv(p.cor,file='cor_p.csv')

r.cor[p.cor>0.05] <- 0

r.cor$from = rownames(r.cor)
p.cor$from = rownames(p.cor)
p_value <-  p.cor %>%
  gather(key = "to", value = "p", -from) %>%
  data.frame()
cor.data<- r.cor %>%
  gather(key = "to", value = "r", -from) %>%
  data.frame() %>%
  left_join(p_value, by=c("from","to")) %>%
  mutate(
    linecolor = ifelse(r > 0,"positive","negative"),
    linesize = abs(r)
  )
head(cor.data)

vertices <- c(as.character(cor.data$from),as.character(cor.data$to)) %>%
  as_tibble() %>%
  group_by(value) %>%
  summarise()
colnames(vertices) <- "name"

vertices <- vertices %>%
  left_join(group,by="name")

vertices$group <- factor(vertices$group, levels = c("Mic","Gene" ))
vertices <- vertices %>%
  arrange(group)

graph <- graph_from_data_frame(cor.data, vertices = vertices, directed = FALSE )
graph

E(graph)$weight <- abs(E(graph)$r)
V(graph)$label <- V(graph)$name
write_graph(graph, "net.graphml", format="graphml")
