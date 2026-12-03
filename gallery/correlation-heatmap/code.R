
library(corrplot)
inputFile="input.txt"

rt=read.table(inputFile,sep="\t",header=T,row.names=1)
rt=t(rt)
M=cor(rt)

pdf(file="corpot1.pdf",width=7,height=7)
corrplot(M,
         method = "circle",
         order = "hclust",
         type = "upper",
         col=colorRampPalette(c("green", "white", "red"))(50)
         )
dev.off()

pdf(file="corpot2.pdf",width=8,height=8)
corrplot(M,
         order="original",
         method = "color",
         number.cex = 0.7,
         addCoef.col = "black",
         diag = TRUE,
         tl.col="black",
         col=colorRampPalette(c("blue", "white", "red"))(50))
dev.off()
