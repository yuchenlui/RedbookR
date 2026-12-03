
library(ggplot2)
library(reshape)
library(aplot)
library(dplyr)
df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

p1 <- ggplot(df, aes(value, sample))+
  geom_point(aes(fill = value), shape = 21, color = "black", size = 4, show.legend = F)+
  labs(y = NULL, x = NULL)+
  scale_fill_gradient(high = "red", low = "blue")+
  theme_classic()+
  theme(axis.text = element_text(size = 14, face = "bold",color = "black"))
p1

df2 <- df[c(1,3:5)]
df2 <- melt(df2)
col <- colorRampPalette(c("#0066b2","#fdbd10","#ec1c24"))(50)
p2 <- ggplot(df2,aes(variable,sample,fill=value))+
  geom_tile(color="black",alpha = 0.8)+
  labs(x=NULL,y=NULL,fill=NULL)+
  scale_fill_gradientn(colours = col)+
  scale_x_discrete(position = "top")+
  theme_void()+
  theme(axis.text.x = element_text(color = "black",size=14, angle = 45,
                                   hjust = 0.5, vjust = 0.5, face = "bold"),
        axis.text.y = element_blank(),
        legend.position = "right")
p2

p1%>%insert_right(p2,width = 0.3)
