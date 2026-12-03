
library(ggplot2)
library(reshape2)
library(dplyr)

df <- read.table("data.txt",header = T,sep='\t')

df2 <- melt(df, id.vars = c("sample","group"),
            measure.vars = c('value5','value4','value3',
                             'value2','value1'))
df2$group <- factor(df$group,levels = c("group1","group2"))
df2$sample <- factor(df$sample,levels = c("OR4K2","OR4K1","GRPIN2","OR9G1","SULT1A3","OR4Q3",
                                         "PDPR","CYP2D6","PRAMEF18"))

df2$value <- ifelse(df2$group=="group2",-df2$value,df2$value)

df2 %>%
  ggplot()+
  geom_col(aes(sample, value, fill = variable), width = 0.9)+
  coord_flip()+
  scale_fill_manual(values = c(value1="#d20962",
                               value2="#f47721",
                               value3="#7ac143",
                               value4="#00a78e",
                               value5="#00bce4"))+
  geom_hline(yintercept = 0,
             color = "black", linetype = 1,linewidth=0.6)+
  theme_bw()+
  theme(panel.grid.major.y = element_blank(),
        axis.text.x = element_text(color = "black", size = 13),
        axis.text.y = element_text(color = "black",size = 14,face = "italic"),
        axis.title = element_text(color = "black",size = 16),
        legend.position = "top",
        legend.title = element_blank(),
        legend.text = element_text(color = "black",size = 15))+
  labs(x=NULL,y="Frequency")+
  scale_y_continuous(breaks = seq(-400, 400, 200),
                     labels = as.character(abs(seq(-400, 400, 200))),
                     limits = c(-480, 480))->p1
p1

df3 <- df %>%
  melt(id.vars = c("sample","group"),
       measure.vars = c('value5','value4','value3',
                        'value2','value1')) %>%
  select(sample,value) %>%
  group_by(sample) %>%
  summarise_all(sum)
df3 <- df3[order(abs(df3$value),decreasing=TRUE),]

df2$sample <- factor(df$sample,levels = df3$sample)

df2 %>%
  ggplot()+
  geom_col(aes(sample, value, fill = variable), width = 0.9)+
  coord_flip()+
  scale_fill_manual(values = c(value1="#d20962",
                               value2="#f47721",
                               value3="#7ac143",
                               value4="#00a78e",
                               value5="#00bce4"))+
  geom_hline(yintercept = 0,
             color = "black", linetype = 1,linewidth=0.6)+
  theme_bw()+
  theme(panel.grid.major.y = element_blank(),
        axis.text.x = element_text(color = "black", size = 13),
        axis.text.y = element_text(color = "black",size = 14,face = "italic"),
        axis.title = element_text(color = "black",size = 16),
        legend.position = "top",
        legend.title = element_blank(),
        legend.text = element_text(color = "black",size = 15))+
  labs(x=NULL,y="Frequency")+
  scale_y_continuous(breaks = seq(-400, 400, 200),
                     labels = as.character(abs(seq(-400, 400, 200))),
                     limits = c(-480, 480))->p2
p2

df2$sample <- factor(df$sample,levels = rev(df3$sample))
df2 %>%
  ggplot()+
  geom_col(aes(sample, value, fill = variable), width = 0.9)+
  coord_flip()+
  scale_fill_manual(values = c(value1="#d20962",
                               value2="#f47721",
                               value3="#7ac143",
                               value4="#00a78e",
                               value5="#00bce4"))+
  geom_hline(yintercept = 0,
             color = "black", linetype = 1,linewidth=0.6)+
  theme_bw()+
  theme(panel.grid.major.y = element_blank(),
        axis.text.x = element_text(color = "black", size = 13),
        axis.text.y = element_text(color = "black",size = 14,face = "italic"),
        axis.title = element_text(color = "black",size = 16),
        legend.position = "top",
        legend.title = element_blank(),
        legend.text = element_text(color = "black",size = 15))+
  labs(x=NULL,y="Frequency")+
  scale_y_continuous(breaks = seq(-400, 400, 200),
                     labels = as.character(abs(seq(-400, 400, 200))),
                     limits = c(-480, 480))->p3
p3

df3$x <- c(5,4,6,3,7,2,8,1,9)
df4 <- df3[order(df3$x),]
df2$sample <- factor(df$sample,levels = df4$sample)
df2 %>%
  ggplot()+
  geom_col(aes(sample, value, fill = variable), width = 0.9)+
  coord_flip()+
  scale_fill_manual(values = c(value1="#d20962",
                               value2="#f47721",
                               value3="#7ac143",
                               value4="#00a78e",
                               value5="#00bce4"))+
  geom_hline(yintercept = 0,
             color = "black", linetype = 1,linewidth=0.6)+
  theme_bw()+
  theme(panel.grid.major.y = element_blank(),
        axis.text.x = element_text(color = "black", size = 13),
        axis.text.y = element_text(color = "black",size = 14,face = "italic"),
        axis.title = element_text(color = "black",size = 16),
        legend.position = "top",
        legend.title = element_blank(),
        legend.text = element_text(color = "black",size = 15))+
  labs(x=NULL,y="Frequency")+
  scale_y_continuous(breaks = seq(-400, 400, 200),
                     labels = as.character(abs(seq(-400, 400, 200))),
                     limits = c(-480, 480))->p4
p4

df3$x2 <- c(1,9,2,8,3,7,4,6,5)
df5 <- df3[order(df3$x2),]
df2$sample <- factor(df$sample,levels = df5$sample)
df2 %>%
  ggplot()+
  geom_col(aes(sample, value, fill = variable), width = 0.9)+
  coord_flip()+
  scale_fill_manual(values = c(value1="#d20962",
                               value2="#f47721",
                               value3="#7ac143",
                               value4="#00a78e",
                               value5="#00bce4"))+
  geom_hline(yintercept = 0,
             color = "black", linetype = 1,linewidth=0.6)+
  theme_bw()+
  theme(panel.grid.major.y = element_blank(),
        axis.text.x = element_text(color = "black", size = 13),
        axis.text.y = element_text(color = "black",size = 14,face = "italic"),
        axis.title = element_text(color = "black",size = 16),
        legend.position = "top",
        legend.title = element_blank(),
        legend.text = element_text(color = "black",size = 15))+
  labs(x=NULL,y="Frequency")+
  scale_y_continuous(breaks = seq(-400, 400, 200),
                     labels = as.character(abs(seq(-400, 400, 200))),
                     limits = c(-480, 480))->p5
p5

library(patchwork)
patch <- (p2+p3)/(p4+p5)
guide_area()/(p1+patch+plot_layout(widths = c(1.5,2)))+
  plot_layout(heights = c(0.2,2))+
  plot_layout(guides = 'collect')+
  plot_annotation(
    tag_levels = c('A', '1'),
    tag_prefix = 'Fig. ',
    tag_sep = '.',
  ) & theme(plot.tag.position = c(0, 1.05),
            plot.tag = element_text(size = 15, hjust = 0, vjust = 0,color="red")
  )
