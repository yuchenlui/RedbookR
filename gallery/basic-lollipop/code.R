
library(ggpubr)
inputFile="input.txt"
outFile="Lollipop.pdf"

rt=read.table(inputFile,header=T,sep="\t",check.names=F)

pdf(file=outFile,width=7,height=6)
ggdotchart(rt, x="Term", y="Count", color = "ONTOLOGY",group = "ONTOLOGY",
          palette = "aaas",
          legend = "right",
          sorting = "descending",
          add = "segments",
          rotate = TRUE,
          dot.size = 5,
          label = round(rt$Count),
          font.label = list(color="white",size=9, vjust=0.5),
          ggtheme = theme_pubr())
dev.off()
