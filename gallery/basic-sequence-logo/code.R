
library(ggseqlogo)

data(ggseqlogo_sample)
df1<-pfms_dna
df2<-seqs_aa
df3<-seqs_dna$MA0011.1
df4<-pfms_dna$MA0031.1

ggseqlogo(df1)
ggseqlogo(df3)

p1<-ggseqlogo(df3,method="bits")
p2<-ggseqlogo(df3,method="probability")
cowplot::plot_grid(p1,p2,ncol=1)

ggseqlogo(df1, facet = "wrap",ncol = 1)
ggseqlogo(df1, facet = "wrap",ncol = 2)

ggseqlogo(df1, facet = "wrap",ncol = 2, seq_type="dna")
ggseqlogo(df2, facet = "wrap",ncol = 2, seq_type="aa")

list_col_schemes(v = T)
ggseqlogo(df1,col_scheme='clustalx')
ggseqlogo(df1,col_scheme='taylor')
col1<-make_col_scheme(chars = c("A","G", "T", "C"),
                        groups = c("g1","g2", "g3","g4"),
                        cols = c("red","green","blue","yellow"))
ggseqlogo(df1,col_scheme=col1)
col2<-make_col_scheme(chars=c("A","G", "T", "C"),
                      values=1:4,
                      name='group')
ggseqlogo(df1,col_scheme=col2)

list_fonts(v = T)
a<-ggseqlogo(df3,font="xkcd_regular")
b<-ggseqlogo(df3,font="roboto_slab_regular")
c<-ggseqlogo(df3,font="helvetica_regular")
d<-ggseqlogo(df3,font="helvetica_light")
cowplot::plot_grid(a,b,c,d,ncol=2)

a<-ggseqlogo(df3,stack_width=1)
b<-ggseqlogo(df3,stack_width=0.5)
cowplot::plot_grid(a,b,ncol=1)

p1<-ggplot2::ggplot()+geom_logo(df3)+theme_logo()
p1
p1+ggplot2::annotate("text", x=6, y=1, label="This is a text\n annotation!")
p1+ggplot2::annotate("segment", x=1, xend = 3, y=1.5, yend = 1.5, size=3)
p1+ggplot2::annotate("rect", xmin = 6.5, xmax = 7.5, ymin = -0.05, ymax = 0.8,
                     alpha=0.2, col="grey", fill="green")

library(ggplot2)
col1<-make_col_scheme(chars = c("A","G", "T", "C"),
                      groups = c("g1","g2", "g3","g4"),
                      cols = c("red","green","blue","yellow"))
ggplot()+geom_logo(df1$MA0018.2,
                            method="bits",
                            seq_type="dna",
                            col_scheme=col1,
                            font="xkcd_regular",
                            stack_width=0.8
                            )+
  annotate("text", x=5.5, y=2, color='red',label="This is a text\n annotation!")+
  annotate("segment", x=4.5, xend = 6.5, y=1.6, yend = 1.6, size=3)+
  annotate("rect", xmin = 2.5, xmax = 3.5, ymin = -0.05, ymax = 2.05,
           alpha=0.2, col="grey", fill="green")+
  theme_logo()
