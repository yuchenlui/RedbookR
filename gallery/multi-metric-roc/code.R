
library(pROC)
inputFile="input.txt"
outFile="ROC.pdf"

rt=read.table(inputFile,header=T,sep="\t",check.names=F,row.names=1)
y=colnames(rt)[1]

bioCol=c("red","blue","green","yellow")
if(ncol(rt)>4){
	bioCol=rainbow(ncol(rt))}

pdf(file=outFile,width=5,height=5)
roc1=roc(rt[,y], as.vector(rt[,2]))
aucText=c( paste0(colnames(rt)[2],", AUC=",sprintf("%0.3f",auc(roc1))) )
plot(roc1, col=bioCol[1])
for(i in 3:ncol(rt)){
	roc1=roc(rt[,y], as.vector(rt[,i]))
	lines(roc1, col=bioCol[i-1])
	aucText=c(aucText, paste0(colnames(rt)[i],", AUC=",sprintf("%0.3f",auc(roc1))) )
}
legend("bottomright", aucText,lwd=2,bty="n",col=bioCol[1:(ncol(rt)-1)])
dev.off()
