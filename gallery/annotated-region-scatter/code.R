
library(ggplot2)
library(ggrepel)

df <- read.table("data.txt",sep="\t",header = T, check.names = F)

df$G <- ifelse(abs(df$x)>=30|abs(df$y)>=30, "Y","N")
df$G2 <- ifelse(df$x>=30&abs(df$y)<=30, "g1", ifelse(df$x<=-30&abs(df$y)<=30, "g2", ifelse(abs(df$x<=30)&df$y>=30, "g3",ifelse(abs(df$x<=30)&df$y<=-30,"g4", "g5"))))

df$label <- ifelse(abs(df$x)>=40|abs(df$y)>=40, df$sample,"")

p1 <- ggplot(df, aes(x,y))+
  geom_vline(xintercept = 30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_vline(xintercept = -30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_hline(yintercept = 30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_hline(yintercept = -30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_point(aes(color = G), shape = 16, size = 4, alpha = 0.8)+
  scale_color_manual(values = c("grey80","#ea4c89"))+
  labs(x = "xxxxxxxxxxx\nxxxxxxx", y = "XXXXXXXXXXXXX\nXXXXXX")+
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = "none")+
  annotate("rect", xmin = -Inf, xmax = -30, ymin = -30, ymax = 30, alpha = 0.2,fill="#ea4c89")+
  annotate("rect", xmin = 30, xmax = Inf, ymin = -30, ymax = 30, alpha = 0.2,fill="#ea4c89")+
  annotate("rect", xmin = -30, xmax = 30, ymin = -Inf, ymax = -30, alpha = 0.2,fill="#ea4c89")+
  annotate("rect", xmin = -30, xmax = 30, ymin = 30, ymax = Inf, alpha = 0.2,fill="#ea4c89")+
  geom_text_repel(aes(label = label),
                  color="#ea4c89",
                  max.overlaps = 10000,
                  size=4,
                  box.padding=unit(0.8,'lines'),
                  point.padding=unit(0.8, 'lines'),
                  segment.color='black',
                  show.legend=FALSE)
p1

p2 <- ggplot(df, aes(x,y))+
  geom_vline(xintercept = 30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_vline(xintercept = -30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_hline(yintercept = 30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_hline(yintercept = -30, lty="dashed", color = "grey50", linewidth = 0.8)+
  geom_point(aes(color = G2), shape = 16, size = 4, alpha = 0.8)+
  scale_color_manual(values = c("g5"="grey80",
                                "g2"="#4dc9f6",
                                "g1"="#f67019",
                                "g4"="#f53794",
                                "g3"="#acc236"))+
  labs(x = "xxxxxxxxxxx\nxxxxxxx", y = "XXXXXXXXXXXXX\nXXXXXX", color=NULL)+
  theme_bw()+
  theme(panel.grid = element_blank())+
  annotate("rect", xmin = -Inf, xmax = -30, ymin = -30, ymax = 30, alpha = 0.2, fill="#4dc9f6")+
  annotate("rect", xmin = 30, xmax = Inf, ymin = -30, ymax = 30, alpha = 0.2, fill="#f67019")+
  annotate("rect", xmin = -30, xmax = 30, ymin = -Inf, ymax = -30, alpha = 0.2, fill="#f53794")+
  annotate("rect", xmin = -30, xmax = 30, ymin = 30, ymax = Inf, alpha = 0.2, fill="#acc236")+
  geom_text_repel(aes(label = label,color=G2),
                  max.overlaps = 10000,
                  size=4,
                  box.padding=unit(0.8,'lines'),
                  point.padding=unit(0.8, 'lines'),
                  segment.color='black',
                  show.legend=FALSE)+
  guides(color=guide_legend(override.aes = list(size=5,alpha=1)))
p2

cowplot::plot_grid(p1,p2,rel_widths = c(1,1.2),ncol = 2)
