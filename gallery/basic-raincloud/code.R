
library(ggplot2)
library(palmerpenguins)
library(tidyverse)
library(ggforce)
library(gghalves)
library(ggdist)

df <- penguins
df <- df %>%
  drop_na()

p1 <- ggplot(df, aes(x=species, y=flipper_length_mm, fill=species))+
  geom_violin()+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00","#79ceb8"))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = 'black',size=12),
        axis.title = element_text(color = 'black',size=15),
        legend.position = "none")
p1

p2 <- ggplot(df, aes(x=species, y=flipper_length_mm, fill=species))+
  geom_violin()+
  geom_sina(alpha=0.5,size=2,color="black")+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00","#79ceb8"))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = 'black',size=12),
        axis.title = element_text(color = 'black',size=15),
        legend.position = "none")
p2

p3 <- ggplot(df, aes(x=species, y=flipper_length_mm, fill=sex))+
  geom_violin()+
  geom_sina(alpha=0.5,size=2,color="black")+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00"))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = 'black',size=12),
        axis.title = element_text(color = 'black',size=15),
        legend.title = element_text(color = 'red',size=15),
        legend.text = element_text(color = 'black',size=10))
p3

p4 <- ggplot(df, aes(x=species, y=flipper_length_mm, fill=species))+
  geom_half_violin()+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00","#79ceb8"))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = 'black',size=12),
        axis.title = element_text(color = 'black',size=15),
        legend.position = "none")
p4

p5 <- ggplot(df,aes(species,flipper_length_mm,fill=species))+
  geom_half_violin(position = position_nudge(x=0.25),side = "r",width=0.8,color=NA)+
  geom_boxplot(width=0.4,size=1.2,outlier.color =NA)+
  geom_jitter(aes(fill=species),shape=21,size=2.5,width=0.2)+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00","#79ceb8"))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = 'black',size=12),
        axis.title = element_text(color = 'black',size=15),
        legend.position = "none")
p5

p6 <- ggplot(df,aes(species,flipper_length_mm,fill=species))+
  geom_half_violin(position = position_nudge(x=0.25),side = "r",width=0.8)+
  geom_jitter(aes(fill=species),shape=21,size=2,width=0.15,color='black')+
  coord_flip()+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00","#79ceb8"))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = 'black',size=12),
        axis.title = element_text(color = 'black',size=15),
        legend.position = "none")
p6

p7 <- ggplot(df,aes(species,flipper_length_mm,fill=species))+
  stat_slab(aes(thickness = after_stat(pdf * n)),scale = 0.7)+
  stat_dotsinterval(side = "bottom",
                    scale = 0.7,
                    slab_size = NA)+
  coord_flip()+
  scale_fill_manual(values = c("#5cc3e8","#ffdb00","#79ceb8"))+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = 'black',size=12),
        axis.title = element_text(color = 'black',size=15),
        legend.position = "none")
p7

cowplot::plot_grid(p1,p2,p3,p4,p5,p7, ncol = 3)
