
library(MicrobiotaProcess)
library(dplyr)
library(ggplot2)
library(phyloseq)
library(ggtree)

sample <- read.table("sample.txt",check.names = F, row.names = 1, header = 1, sep = "\t")
OTU<- read.table("otu.txt",check.names = F, row.names = 1, header = 1, sep = "\t")
Tax <- read.table("tax.txt",check.names = F, row.names = 1, header = 1, sep = "\t")

ps <- phyloseq(sample_data(sample),
               otu_table(as.matrix(OTU), taxa_are_rows=TRUE),
               tax_table(as.matrix(Tax)))
ps

df <- ps %>% as.MPSE()
df

taxa.tree <- df %>%
  mp_extract_tree(type="taxatree")
taxa.tree

ggtree(
  taxa.tree,
  linewidth=0.6,
  color = "black",
  size = 0.3) +
  geom_tiplab(size=2, offset=0.1)+
  geom_point(data = td_filter(!isTip),
             fill="white",
             size=2,
             shape=21)+
  geom_hilight(
    data = td_filter(nodeClass == "Phylum"),
    mapping = aes(node = node, fill = label))+
  scale_fill_manual(
    values=c("#3be8b0", "#1aafd0", "#6a67ce","#ffb900","#fc636b"),
    guide=guide_legend(keywidth=1, keyheight=1),
    name="Phylum")

ggtree(
  taxa.tree,
  layout="radial",
  linewidth=0.6,
  color = "black",
  size = 0.3) +
  geom_tiplab(size=3, offset=0.1)+
  geom_point(data = td_filter(!isTip),
             fill="white",
             size=2,
             shape=21)+
  geom_hilight(
    data = td_filter(nodeClass == "Phylum"),
    mapping = aes(node = node, fill = label))+
  scale_fill_manual(
    values=c("#3be8b0", "#1aafd0", "#6a67ce","#ffb900","#fc636b"),
    guide=guide_legend(keywidth=1, keyheight=1),
    name="Phylum")

ggtree(
  taxa.tree,
  layout="radial",
  linewidth=0.6,
  color = "black",
  size = 0.3) +
  geom_tiplab(size=3, offset=0.1)+
  geom_point(data = td_filter(!isTip),
             fill="white",
             size=2,
             shape=21)+
  geom_hilight(
    data = td_filter(nodeClass == "Class"),
    mapping = aes(node = node, fill = label))+
  labs(fill="Class")

ggtree(
  taxa.tree,
  layout="radial",
  linewidth=0.6,
  color = "black",
  size = 0.3) +
  geom_tiplab(size=3, offset=0.1)+
  geom_point(data = td_filter(!isTip),
             fill="white",
             size=2,
             shape=21)+
  geom_hilight(
    data = td_filter(nodeClass == "Phylum"),
    mapping = aes(node = node, fill = label))+
  scale_fill_manual(
    values=c("#3be8b0", "#1aafd0", "#6a67ce","#ffb900","#fc636b"),
    guide=guide_legend(keywidth=1, keyheight=1),
    name="Phylum")

ggtree(
  taxa.tree,
  layout="circular",
  linewidth=0.6,
  color = "black",
  size = 0.3) +
  geom_tiplab(size=3, offset=0.1)+
  geom_point(data = td_filter(!isTip),
             fill="white",
             size=2,
             shape=21)+
  geom_hilight(
    data = td_filter(nodeClass == "Phylum"),
    mapping = aes(node = node, fill = label))+
  scale_fill_manual(
    values=c("#3be8b0", "#1aafd0", "#6a67ce","#ffb900","#fc636b"),
    guide=guide_legend(keywidth=1, keyheight=1),
    name="Phylum")
