
library(plyr)
library(ggpubr)
inputFile="input.txt"
outFile="boxplot.pdf"

rt=read.table(inputFile, sep="\t", header=T, check.names=F)
x=colnames(rt)[2]
y=colnames(rt)[3]
colnames(rt)=c("id","Type","expression")

med=ddply(rt,"Type",summarise,med=median(expression))
rt$Type=factor(rt$Type, levels=med[order(med[,"med"],decreasing = T),"Type"])

col=rainbow(length(levels(factor(rt$Type))))
p=ggboxplot(rt, x="Type", y="expression", color = "Type",
       palette = col,
       ylab=y,
       xlab=x,
       legend = "right")
pdf(file=outFile, width=10, height=6)
p+rotate_x_text(60)
dev.off()
