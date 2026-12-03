
library(ggplot2)
library(scatterpie)
library(reshape2)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

df1 <- melt(df, id.vars = c("X","Y","X2","Y2","n BGCs"))
df1$X <- factor(df1$X, levels = df$X[1:10])
df1$Y <- factor(df1$Y, levels = c("groupA","groupB"))

ggplot() +
  geom_scatterpie(data=df1, aes(X2,Y2,
                                r = `n BGCs`*0.35),
                  cols = 'variable',
                  long_format = T, color = "transparent")+
  geom_scatterpie_legend(df1$`n BGCs`*0.5,
                         x = 5, y = 2,
                         labeller = function(x) x * 2)+
  coord_fixed(ratio = 1)+
  theme_bw()+
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1, size = 10),
        axis.text.y = element_text(size=10))+
  scale_x_continuous(breaks = c(1,2,3,4,5,6,7,8,9,10),
                     labels = df$X[1:10],
                     minor_breaks = seq(1, 10, 1))+
  scale_y_continuous(breaks = c(1,2),
                     labels = c("groupA","groupB"),
                     minor_breaks = seq(1, 2, 1))+
  scale_fill_manual(values = c(SpeciesA="#037ef3",SpeciesB="#f85a40",
                               SpeciesC="#00c16e",SpeciesD="#7552cc",
                               SpeciesE="#0cb9c1",SpeciesF="#f48924"),
                    name="Species")+
  labs(x=NULL,y=NULL)+
  annotate("text", x = 4, y = 2.5, label = "***", size=6, color = "black")+
  annotate("text", x = 8, y = 2.5, label = "**", size=6, color = "black")
