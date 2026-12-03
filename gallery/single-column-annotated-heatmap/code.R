
library(ggplot2)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

col <- colorRampPalette(c("#00d1b2","white","#f99104"))(50)
ggplot(df, aes(X, Y))+
  geom_tile(aes(fill = value), width = 0.3, color = "white", linewidth = 0.1)+
  geom_text(data=df[df$group=="A",], aes(1.8, Y, label = label), vjust = 0.5, hjust = 1)+
  geom_text(data=df[df$group=="B",], aes(3.3, Y, label = label), vjust = 0.5, hjust = 1)+
  geom_segment(aes(x=1.4,xend=1.4,y=0.5,yend=13.5), linetype = 1, color = "black",linewidth=0.6)+
  geom_segment(aes(x=2.7,xend=2.7,y=0.5,yend=13.5), linetype = 1, color = "black",linewidth=0.6)+
  geom_text(aes(1.3, 2, label = "Climatic"), angle = 90)+
  geom_text(aes(1.3, 9, label = "Substrate properties"), angle = 90)+
  geom_text(aes(2.6, 3, label = "Microbial properties"), angle = 90)+
  geom_text(aes(2.6, 9, label = "Water chemistry"), angle = 90)+
  geom_text(data=df[df$group=="A",], aes(2, Y, label = sig), vjust = 0.5, hjust = 0.5, size = 6)+
  geom_text(data=df[df$group=="B",], aes(3.5, Y, label = sig), vjust = 0.5, hjust = 0.5, size = 6)+
  scale_x_continuous(limits = c(1.3,3.8))+
  scale_y_reverse()+
  facet_grid(~ facet, scales = "free")+
  theme_void()+
  theme(legend.position = "bottom",
        strip.background = element_rect(fill = "grey", color = "transparent"),
        strip.text = element_text(color="black",size=15))+
  scale_fill_gradientn(colors = col, limits = c(-0.3,0.3), name = "Standardized regression coefficients",
                       breaks = c(-0.3, 0, 0.3))+
  guides(fill = guide_colorbar(barwidth = 10, title.position = "bottom",title.vjust = 1))
