
library(ggvenn)
library(eulerr)

data <- read.table(file="otu.txt",sep="\t",header=T,check.names=FALSE,row.names = 1)
head(data)
df <- data.frame(A=rowSums(data[,c(1:3)]),
                 B=rowSums(data[,c(4:6)]),
                 C=rowSums(data[,c(7:9)]))
head(df)
df1 <- list()
for (i in 1:length(colnames(df))){
  group<- colnames(df)[i]
  df1[[group]] <- rownames(df)[which(df[,i]!= 0)]
}

ggvenn(df1,
       fill_color = c("#0099e5", "#ff4c4c", "#34bf49"),
       fill_alpha = 0.5,
       show_percentage = T,
       digits = 1,
       set_name_color = "black",
       set_name_size = 5,
       text_color = "black",
       text_size = 4,
       stroke_color = "white",
       stroke_alpha = 0.5,
       stroke_size = 0.5,
       stroke_linetype = "solid",
       )->p1
p1

plot(
  euler(
    df1,
    shape = "circle"
  ),
  fills = list(fill = c( "#ff4c4c", "#0099e5", "#34bf49"),alpha=0.6),
  labels=list(col="black",
              font=2, fontfamily = "serif",
              cex=1.5),
  edges = list(col = "white", lwd=2, lty=1),
  quantities = list(type = c("counts","percent"),
                    cex=1),
)->p2
p2

library(patchwork)
p1+p2+
  plot_annotation(
    tag_levels = c('A', '1'),
    tag_prefix = 'Fig. ',
    tag_sep = '.',
  ) & theme(plot.tag.position = c(0, 0.98),
            plot.tag = element_text(size = 15,
                                    hjust = 0,
                                    vjust = 0,
                                    color="black")
  )
