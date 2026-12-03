
library(ggplot2)
library(aplot)
library(magrittr)

df <- read.table("data.txt",header = 1,check.names = F)
df$group <- factor(df$group,levels = c("F","CK"))
df$species <- factor(df$species,levels = c("Pedobacter","Aridibacter","Devosia","Rhizobium",
                                           "Phenylobacterium","Arthrobacter","Bradvrhizobium",
                                           "Pseudomonas","Gemmatimonas","Sphingomonas"))

col <- colorRampPalette(c("#0066b2","#fdbd10","#ec1c24"))(50)
p1 <- ggplot(df,aes(group,species,fill=value))+
  geom_tile(color="black")+
  geom_text(aes(label = value), color = 'white', size = 5)+
  labs(x=NULL,y=NULL,fill=NULL)+
  scale_fill_gradientn(colours = col)+
  theme_void()+
  theme(axis.text.x = element_text(color = "black",size=12),
        axis.text.y = element_text(color = "black",size=12,hjust = 1),
        legend.position = "right")
p1

p2 <- ggplot(df,aes(species,value,fill=group))+
  geom_col()+
  coord_flip()+
  labs(x=NULL,y=NULL,fill=NULL)+
  scale_fill_manual(values = c("#f0b240","#62d7f6"))+
  theme_classic()+
  theme(axis.text.x = element_text(color = "black",size=12),
        axis.text.y = element_blank(),
        axis.line.x = element_line(color = "black",linewidth = 0.8),
        axis.line.y = element_blank(),
        axis.ticks.y = element_blank(),
        axis.ticks.length.x = unit(-0.15, "cm"),
        axis.ticks.x = element_line(color = "black",linewidth = 0.8),
        legend.position = "right")+
  scale_y_continuous(expand = c(0,0),breaks = c(0,5,10,15,20,25))
p2

p1%>%insert_right(p2,width = 2)
