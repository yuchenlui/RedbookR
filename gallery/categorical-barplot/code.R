
library(ggpubr)
inputFile="input.txt"
outFile="barplot.pdf"

rt=read.table(inputFile,header=T,sep="\t",check.names=F)

pdf(file=outFile,width=7,height=5)
ggbarplot(rt, x="Term", y="Count", fill = "ONTOLOGY", color = "white",
          orientation = "horiz",
          palette = "aaas",
          legend = "right",
          sort.val = "asc",
          sort.by.groups=TRUE)+
          scale_y_continuous(expand=c(0, 0)) + scale_x_discrete(expand=c(0,0))
dev.off()
