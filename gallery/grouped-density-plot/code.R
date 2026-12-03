
library(geomtextpath)
library(tidyverse)
library(ggplot2)
library(palmerpenguins)
library(ggridges)

df <- read.table("data.txt", sep="\t", header=T, check.names=F)

df <- df %>%
  drop_na()

p1 <- df %>%
  ggplot(aes(x = body_mass_g, color = species)) +
  geom_density(linewidth=1.5)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(size = 14))+
  scale_color_manual(values = c("#0099e5","#ff4c4c","#34bf49"))
p1

p2 <- df %>%
  ggplot(aes(x = body_mass_g, color = species)) +
  geom_density(linewidth=1.5)+
  geom_vline(xintercept = mean(df[df$species=="Adelie",]$body_mass_g),
             color = "#0099e5", linetype = "dashed",linewidth=0.6) +
  geom_vline(xintercept = mean(df[df$species=="Chinstrap",]$body_mass_g),
             color = "#ff4c4c", linetype = "dashed",linewidth=0.6)+
  geom_vline(xintercept = mean(df[df$species=="Gentoo",]$body_mass_g),
             color = "#34bf49", linetype = "dashed",linewidth=0.6)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(size = 14))+
  scale_color_manual(values = c("#0099e5","#ff4c4c","#34bf49"))
p2

p3 <- df %>%
  ggplot(aes(x = body_mass_g, color = species)) +
  geom_textdensity(aes(label = species),
                   fontface = 3,
                   linewidth=1.5,
                   hjust = 0.5, vjust = 0.5)+
  geom_vline(xintercept = mean(df[df$species=="Adelie",]$body_mass_g),
             color = "#0099e5", linetype = "dashed",linewidth=0.6) +
  geom_vline(xintercept = mean(df[df$species=="Chinstrap",]$body_mass_g),
             color = "#ff4c4c", linetype = "dashed",linewidth=0.6)+
  geom_vline(xintercept = mean(df[df$species=="Gentoo",]$body_mass_g),
             color = "#34bf49", linetype = "dashed",linewidth=0.6)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(size = 14),
        legend.position = "none")+
  scale_color_manual(values = c("#0099e5","#ff4c4c","#34bf49"))
p3

p4 <- df %>%
  ggplot(aes(x = body_mass_g, fill = species, color = species)) +
  geom_density(linewidth=0,alpha = 0.6)+
  geom_textdensity(aes(label = species),
                   fontface = 3, linewidth=0,
                   hjust = 0.5, vjust = -0.5)+
  scale_y_continuous(expand = c(0,0))+
  geom_vline(xintercept = mean(df[df$species=="Adelie",]$body_mass_g),
             color = "#0099e5", linetype = "dashed",linewidth=0.6) +
  geom_vline(xintercept = mean(df[df$species=="Chinstrap",]$body_mass_g),
             color = "#ff4c4c", linetype = "dashed",linewidth=0.6)+
  geom_vline(xintercept = mean(df[df$species=="Gentoo",]$body_mass_g),
             color = "#34bf49", linetype = "dashed",linewidth=0.6)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text = element_text(size = 10),
        axis.title = element_text(size = 14),
        legend.position = "none")+
  scale_fill_manual(values = c("#0099e5","#ff4c4c","#34bf49"))+
  scale_color_manual(values = c("#0099e5","#ff4c4c","#34bf49"))
p4

library(patchwork)
(p1+p3)/(p2+p4)
