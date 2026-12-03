
library(pheatmap)
expFile="input.txt"
cliFile="clinical.txt"
outFile="heatmap.pdf"
var="Risk"

rt=read.table(expFile, sep="\t", header=T, row.names=1, check.names=F)
Type=read.table(cliFile, sep="\t", header=T, row.names=1, check.names=F)

sameSample=intersect(colnames(rt),row.names(Type))
rt=rt[,sameSample]
Type=Type[sameSample,]
Type=Type[order(Type[,var]),]
rt=rt[,row.names(Type)]

pdf(outFile,height=5,width=8)
pheatmap(rt, annotation=Type,
         color = colorRampPalette(c("blue", "white", "red"))(50),
         cluster_cols =F,
         scale="row",
         show_colnames=F,
         fontsize=7.5,
         fontsize_row=7,
         fontsize_col=5)
dev.off()
