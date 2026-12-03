
library(ggplot2)
library(ggpmisc)
library(dplyr)

df <- read.table("data.txt",sep = "\t",header=1,check.names=FALSE)

ggplot(df,aes(x,y))+
  geom_point(aes(fill=group),shape=21,size=3,alpha=0.5)

ggplot(df,aes(x,y))+
  geom_point(aes(fill=group),shape=21,size=3,alpha=0.5)+
  geom_vline(xintercept = 6.25, linetype = 2, color = "#08538c",linewidth=0.8)
ggplot(df,aes(x,y))+
  geom_point(aes(fill=group),shape=21,size=3,alpha=0.5)+
  geom_vline(xintercept = 6.25, linetype = 2, color = "#08538c",linewidth=0.8)+
  geom_smooth(data = df[df$x<6.25,],
              method = "lm", color = "red",
              formula = y ~ x,
              linetype=1,alpha=0.5,linewidth = 0.8)
ggplot(df,aes(x,y))+
  geom_point(aes(fill=group),shape=21,size=3,alpha=0.5)+
  geom_vline(xintercept = 6.25, linetype = 2, color = "#08538c",linewidth=0.8)+
  geom_smooth(data = df[df$x<6.25,],
              method = "lm", color = "red",
              formula = y ~ x,
              linetype=1,alpha=0.5,linewidth = 0.8)+
  geom_smooth(data = df[df$x>6.25,],
              method = "lm", color = "red",
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.5,linewidth = 0.8)
ggplot(df,aes(x,y))+
  geom_point(aes(fill=group),shape=21,size=3,alpha=0.5)+
  geom_vline(xintercept = 6.25, linetype = 2, color = "#08538c",linewidth=0.8)+
  geom_smooth(data = df[df$x<6.25,],
              method = "lm", color = "red",
              formula = y ~ x,
              linetype=1,alpha=0.5,linewidth = 0.8)+
  geom_smooth(data = df[df$x>6.25,],
              method = "lm", color = "red",
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.5,linewidth = 0.8)+
  stat_poly_eq(data = df[df$x<6.25,],
               formula = y ~ x,
               aes(label = paste(after_stat(eq.label),
                                 after_stat(adj.rr.label),
                                 sep = "~~~")),
               parse = TRUE,label.x = "left")+
  stat_poly_eq(data = df[df$x<6.25,],
               formula = y ~ poly(x, 2, raw = TRUE),
               aes(label = paste(after_stat(eq.label),
                                 after_stat(adj.rr.label),
                                 sep = "~~~")),
               parse = TRUE,label.x = "right")

col<-c("#ec1c24", "#fdbd10", "#0066b2", "#ed7902")
ggplot(df,aes(x,y))+
  geom_point(aes(fill=group),shape=21,size=5,alpha=0.7)+
  geom_vline(xintercept = 6.25, linetype = 2, color = "#08538c",linewidth=0.8)+
  geom_smooth(data = df[df$x<6.25,],
              method = "lm", color = "#84754e",
              formula = y ~ x,
              linetype=1,alpha=0.5,linewidth = 0.8)+
  geom_smooth(data = df[df$x>6.25,],
              method = "lm", color = "#bc0024",
              formula = y ~ poly(x, 2, raw = TRUE),
              linetype=1,alpha=0.5,linewidth = 0.8)+
  stat_poly_eq(data = df[df$x<6.25,],
               formula = y ~ x,
               aes(label = paste(after_stat(eq.label),
                                 after_stat(adj.rr.label),
                                 sep = "~~~")),
               parse = TRUE,label.x = 0.05, label.y = 0.95,
               color = "#84754e")+
  stat_poly_eq(data = df[df$x<6.25,],
               formula = y ~ poly(x, 2, raw = TRUE),
               aes(label = paste(after_stat(eq.label),
                                 after_stat(adj.rr.label),
                                 sep = "~~~")),
               parse = TRUE,label.x = 0.05, label.y = 0.9,
               color = "#bc0024")+
  scale_fill_manual(values = col)+
  theme_bw()+
  theme(axis.text=element_text(color='black',size=14),
        legend.text = element_text(color='black',size=14),
        axis.title = element_text(color='black',size=15),
        panel.grid = element_blank(),
        legend.title = element_blank(),
        legend.position = c(0.9,0.2))+
  labs(x = "XXXXXXX", y = "XXXXXXX\n(XXXXXXXXXXXXX)", fill = NULL)+
  scale_x_continuous(expand = c(0,0))

ggsave(filename = "test.png",
       width = 7,
       height = 6,
       units = "in",
       dpi = 300)
