
library(tidyverse)
library(reshape2)
library(ggplot2)
library(ggprism)

df <- read.table("data.txt",header = T, check.names = F)
data=melt(df)
data$G<-rep(c("T","F","H"), each = 24)
data_label <- data
data_label$ID <- as.numeric(rownames(data_label))

number_of_bar <- nrow(data_label)
angle <-  90 - 360 * (data_label$ID-0.5) /number_of_bar
data_label$hjust<-ifelse(angle < -90, 1, 0)
data_label$angle<-ifelse(angle < -90, angle+180, angle)

p1 <- ggplot(data_label, aes(x=ID, y=value))+
  geom_bar(stat="identity", fill="blue", alpha=0.7) +
  ylim(-75,75) +
  theme_minimal() +
  theme(axis.text = element_blank(),
        axis.title = element_blank(),
        panel.grid = element_blank(),
        plot.margin = unit(rep(-1,4), "cm")) +
  coord_polar(start = 0) +
  geom_text(data=data_label, aes(x=ID, y=value+10, label=variable, hjust=hjust),
            color="black", fontface="bold",alpha=0.6, size=2.5,
            angle= data_label$angle, inherit.aes = F)

p1

data_label = data_label %>% arrange(G, value)
data_label$G<-as.factor(data_label$G)
number_empty_bar <- 3
to_add <- data.frame(matrix(NA, number_empty_bar*nlevels(as.factor(data_label$G)), ncol(data_label)) )
colnames(to_add) <- colnames(data_label)
to_add$G <- rep(levels(data_label$G), each=number_empty_bar)
data_label <- rbind(data_label, to_add)
data_label <- data_label %>% arrange(G)
data_label$ID <- seq(1, nrow(data_label))
number_of_bar <- nrow(data_label)
angle <-  90 - 360 * (data_label$ID-0.5) /number_of_bar
data_label$hjust<-ifelse(angle < -90, 1, 0)
data_label$angle<-ifelse(angle < -90, angle+180, angle)
p2 <- ggplot(data_label, aes(x=ID, y=value, fill=G)) +
  geom_bar(stat="identity", alpha=0.5) +
  ylim(-75,75) +
  theme_minimal() +
  theme(legend.position = "none",
        axis.text = element_blank(),
        axis.title = element_blank(),
        panel.grid = element_blank(),
        plot.margin = unit(rep(-1,4), "cm")) +
  coord_polar() +
  geom_text(data=data_label, aes(x=ID, y=value+10, label=variable, hjust=hjust),
            color="black", fontface="bold",alpha=0.6, size=2.5,
            angle= angle, inherit.aes = F)+
  scale_fill_prism(palette = "candy_bright")

p2
base_data <- data_label %>%
  group_by(G) %>%
  summarize(start=min(ID), end=max(ID) - number_empty_bar) %>%
  rowwise() %>%
  mutate(title=mean(c(start, end)))
p2+geom_segment(data=base_data, aes(x = start, y = -5, xend = end, yend = -5),
                color = "red", alpha=0.8, size=0.8 , inherit.aes = F)+
  geom_text(data=base_data, aes(x = title, y = -18, label=G),
            hjust=c(1,1,0), colour = "black", alpha=0.8, size=4,
            fontface="bold", inherit.aes = F)
