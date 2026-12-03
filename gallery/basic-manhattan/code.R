
library(qqman)
library(CMplot)
library(ggplot2)
library(tidyverse)
library(ggforce)
library(ggprism)
df1 <- gwasResults
head(df1)

manhattan(df1,
          col = c('#30A9DE','#EFDC05','#E53A40','#090707'),
          suggestiveline = -log10(1e-05),
          genomewideline = -log10(5e-08),
          highlight = snpsOfInterest,
          annotatePval = 0.05,
          annotateTop = T,
          main = "XXXXXXXX"
          )

data(pig60K)
data(cattle50K)

CMplot(pig60K,
       chr.den.col=c("black","green","red"),
       file="jpg",
       dpi = 600)

CMplot(cattle50K,
       col=c("#4197d8", "#f8c120", "#413496", "#495226",
             "#d60b6f", "#e66519", "#d581b7", "#83d3ad", "#7c162c", "#26755d"),
       bin.size=1e6, pch=19, type="p",
       band=1, H=1.5, ylim=NULL,
       plot.type=c("m","c","q","d"), multracks=FALSE, points.alpha=100L, cex=c(0.5,1,1),
       r=0.3, outward=FALSE, ylab=expression(-log[10](italic(p))),
       ylab.pos=3, xticks.pos=1, mar = c(3,6,3,3), threshold = NULL,
       threshold.col="red", threshold.lwd=1, threshold.lty=2,
       amplify= TRUE, signal.cex = 1.5, signal.pch = 19,
       signal.col=NULL, signal.line=2, highlight=NULL, highlight.cex=1,
       highlight.pch=19, highlight.type="p", highlight.col="red",
       highlight.text=NULL, highlight.text.col="black", highlight.text.cex=1,
       highlight.text.font=3, chr.labels=NULL, chr.border=FALSE,
       chr.labels.angle=0, chr.den.col="black", chr.pos.max=FALSE, cir.band=1,
       cir.chr=TRUE, cir.chr.h=1.5,
       LOG10=TRUE, box=FALSE, conf.int=TRUE,
       conf.int.col=NULL, file.output=TRUE, file="pdf",
       dpi=300, height=NULL, width=NULL, main="", main.cex=1.5,
       main.font=2, verbose=TRUE)

df <- gwasResults
df %>%
  group_by(CHR) %>%
  summarise(df_chr_len=max(BP)) %>%
  mutate(total = cumsum(df_chr_len) - df_chr_len) %>%
  select(-df_chr_len) %>%
  left_join(df, ., by="CHR") %>%
  arrange(CHR, BP) %>%
  mutate( BPcum = BP + total)->df_SNP_position

head(df_SNP_position)

X_axis <-  df_SNP_position %>% group_by(CHR) %>% summarize(center=( max(BPcum) +min(BPcum) ) / 2 )
data <- df_SNP_position %>%
  mutate( is_highlight=ifelse(SNP %in% snpsOfInterest, "yes", "no")) %>%
  mutate( is_annotate=ifelse(-log10(P)>10, "yes", "no"))
ggplot(data, aes(x=BPcum, y=-log10(P))) +
  geom_point(aes(color=as.factor(CHR)),alpha=0.8, size=1.5)+
  scale_color_manual(values = rep(c('#30A9DE','#EFDC05','#E53A40','#090707'), 22 ))+
  scale_x_continuous(label = X_axis$CHR, breaks= X_axis$center)+
  scale_y_continuous(expand = c(0, 0) ) +
  geom_hline(yintercept = c(6, -log10(0.05/nrow(df_SNP_position))),
             color = c('green', 'red'),size = 1.2,
             linetype = c("dotted", "twodash")) +
  geom_point(data=subset(data, is_highlight=="yes"), color="green",
             size=2)+facet_zoom(x = BPcum >= 3000 & BPcum <=3500)+
  theme_prism(palette = "flames",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  theme(legend.position = "none",
        panel.grid = element_blank(),
        panel.border = element_blank(),
        axis.line.x = element_line(),
        axis.line.y = element_line())
