
library(ggplot2)
library(aplot)
library(reshape2)
library(magrittr)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

df$sample <- factor(df$sample,levels = c("OR4K2","OR4K1","GRPIN2","OR9G1","SULT1A3","OR4Q3",
                                          "PDPR","CYP2D6","PRAMEF18"))

p1 <- ggplot(df[df$group=="group1",],
             aes(sample, value1))+
  geom_col(aes(fill = Fill))+
  geom_text(aes(y = value1+3, label = value1))+
  coord_flip()+
  scale_y_continuous(expand = c(0,0),
                     limits = c(0,90),
                     breaks = seq(0, 90, 10))+
  labs(subtitle = "group1")+
  theme_void()+
  theme(axis.text.y = element_text(size = 12, vjust = 0.5),
        axis.text.x = element_text(size = 10),
        plot.subtitle = element_text(hjust = 0, size = 14),
        legend.position = "none")+
  scale_fill_manual(values = c("#9cc63a","#5bc1ec","#fa7a1b","#ffde7b"))
p1
p2 <- ggplot(df[df$group=="group2",], aes(sample, -value1))+
  geom_col(aes(fill = Fill))+
  geom_text(aes(y = -value1-4, label = value1))+
  coord_flip()+
  scale_y_continuous(expand = c(0,0),
                     limits = c(-90,0),
                     breaks = seq(-90, 0, 10),
                     labels = as.character(abs(seq(-90, 0, 10))))+
  labs(subtitle = "group2")+
  theme_void()+
  theme(axis.text.x = element_text(size = 10),
        plot.subtitle = element_text(hjust = 1, size = 14),
        legend.position = "none")+
  scale_fill_manual(values = c("#9cc63a","#5bc1ec","#fa7a1b","#ffde7b"))
p2
p1%>%insert_left(p2, width = 1)

df2 <- melt(df, id.vars = c("sample","group"),
            measure.vars = c('value5','value4','value3',
                             'value2','value1'))
df2$group <- factor(df2$group,levels = c("group1","group2"))
df2$sample <- factor(df2$sample,levels = c("OR4K2","OR4K1","GRPIN2","OR9G1","SULT1A3","OR4Q3",
                                          "PDPR","CYP2D6","PRAMEF18"))

p3 <- ggplot(df2[df2$group=="group1",],
             aes(sample, value))+
  geom_col(aes(fill = variable))+
  coord_flip()+
  scale_y_continuous(expand = c(0,0),
                     limits = c(0,480),
                     breaks = seq(0, 450, 50))+
  labs(subtitle = "group1")+
  theme_void()+
  theme(axis.text.y = element_text(size = 12, vjust = 0.5),
        axis.text.x = element_text(size = 10),
        plot.subtitle = element_text(hjust = 0, size = 14),
        legend.position = "none")+
  scale_fill_manual(values = c("#9cc63a","#5bc1ec","#fa7a1b","#ffde7b","#ff6b6b"))
p3
p4 <- ggplot(df2[df2$group=="group2",],
             aes(sample, -value))+
  geom_col(aes(fill = variable))+
  coord_flip()+
  scale_y_continuous(expand = c(0,0),
                     limits = c(-480,0),
                     breaks = seq(-450, 0, 50),
                     labels = as.character(abs(seq(-450, 0, 50))))+
  labs(subtitle = "group2")+
  theme_void()+
  theme(axis.text.x = element_text(size = 10),
        plot.subtitle = element_text(hjust = 1, size = 14),
        legend.position = "none")+
  scale_fill_manual(values = c("#9cc63a","#5bc1ec","#fa7a1b","#ffde7b","#ff6b6b"))
p4
p3%>%insert_left(p4, width = 1)
