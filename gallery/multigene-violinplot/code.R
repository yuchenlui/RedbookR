
library(reshape2)
library(ggpubr)
inputFile="input.txt"
outFile="vioplot.pdf"

rt=read.table(inputFile,header=T,sep="\t",check.names=F,row.names=1)
x=colnames(rt)[1]
colnames(rt)[1]="Type"

data=melt(rt,id.vars=c("Type"))
colnames(data)=c("Type","Gene","Expression")

p=ggviolin(data, x="Gene", y="Expression", color = "Type",
	     ylab="Gene expression",
	     xlab=x,
	     legend.title=x,
	     add.params = list(fill="white"),
	     palette = c("blue","red"),
	     width=1, add = "boxplot")
p=p+rotate_x_text(60)
p1=p+stat_compare_means(aes(group=Type),
	      method="wilcox.test",
	      symnum.args=list(cutpoints = c(0, 0.001, 0.01, 0.05, 1), symbols = c("***", "**", "*", " ")),
	      label = "p.signif")

pdf(file=outFile, width=6, height=5)
print(p1)
dev.off()
