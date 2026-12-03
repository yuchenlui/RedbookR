
library(ggplot2)
library(reshape2)
library(ggpubr)
library(ggprism)

df <- read.table("data.txt",header = T, check.names = F)
data=melt(df)
data$G<-rep(c("T","F","H"), each = 24)

p1<-ggplot(data,aes(G,value,color=G,fill=G))+
  geom_bar(stat="summary",fun=mean,position="dodge")+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.3)+
  labs(x="Samples",y=NULL)+
  theme_prism(palette = "candy_bright",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_fill_prism(palette = "candy_bright")
p1

p2<-p1+facet_grid(~group,scales = 'free')
p2

p3<-p2+geom_signif(comparisons = list(c("F","H"),
                                      c("H","T"),
                                      c("F","T")),
                   map_signif_level = T,
                   test = "t.test",
                   y_position = c(50,55,60),
                   tip_length = c(c(0.01,0.01),
                                  c(0.01,0.01),
                                  c(0.01,0.01)),
                   size=0.8,color="black")
p3

p4<-p3+geom_point(data=data,aes(G,value),size=2,pch=20,color="black")
p4

p5<-p3+geom_jitter(width = 0.2,size=2,pch=20,color="black")
p5

ggplot(data,aes(G,value,color=G,fill=G))+
  geom_bar(stat="summary",fun=mean,position="dodge")+
  geom_jitter(width = 0.2,size=2,pch=20,color="black")+
  stat_summary(fun.data = 'mean_sd', geom = "errorbar", width = 0.3)+
  labs(x="Samples",y=NULL)+
  facet_grid(~group,scales = 'free')+
  theme_prism(palette = "candy_bright",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_fill_prism(palette = "candy_bright")+
  geom_signif(comparisons = list(c("F","H"),
                                 c("H","T"),
                                 c("F","T")),
              map_signif_level = T,
              test = "t.test",
              y_position = c(50,55,60),
              tip_length = c(c(0.01,0.01),
                             c(0.01,0.01),
                             c(0.01,0.01)),
              size=0.8,color="black")

df <- read.table("data2.txt",header = T, check.names = F)
data=melt(df)
data$er=data$value/10
ggplot(data,aes(variable,value,fill=group))+
  geom_bar(size = 1.5,position="dodge", stat="identity",width = 0.8)+
  geom_errorbar(aes(ymin = value-er, ymax = value+er,color=group),
                width = 0.2,position = position_dodge(width = 0.8),cex=1.2)+
  labs(x="",y=NULL)+
  theme_bw()+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=12),
        legend.text = element_text(color='#333c41',size=12),
        legend.title = element_text(color='red',size=13))+
  scale_y_continuous(expand = c(0, 0), limit = c(0, 23))+
  annotate("rect", xmin = 0.5, xmax = 1.5, ymin = 0, ymax = 23, alpha = 0.4,fill="#dde2e0") +
  annotate("rect", xmin = 1.5, xmax = 2.5, ymin = 0, ymax = 23, alpha = 0.4,fill="#0081b4") +
  annotate("rect", xmin = 2.5, xmax = 3.5, ymin = 0, ymax = 23, alpha = 0.4,fill="#96cbb3") +
  annotate("rect", xmin = 3.5, xmax = 4.5, ymin = 0, ymax = 23, alpha = 0.4,fill="#91be3e") +
  scale_fill_manual(values=c("#004a77","#00adee","#ff8100"))+
  scale_color_manual(values=c("#004a77","#00adee","#ff8100"))+
  annotate('text', label = '**', x =0.65, y =21, angle=-90, size =5,color="#004a77")+
  annotate('text', label = '***', x =2.9, y =21, angle=-90, size =5,color="#00adee")
