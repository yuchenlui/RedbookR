
library(fmsb)
inputFile="input.txt"
outFile="radar.pdf"
col="red"

data=read.table(inputFile,header=T,sep="\t",row.names=1,check.names=F)
data=as.data.frame(t(data))
maxValue=ceiling(max(abs(data))*10)/10
data=rbind(rep(maxValue,ncol(data)),rep(-maxValue,ncol(data)),data)

pdf(file=outFile,height=7,width=7)
radarchart( data, axistype=1,
            pcol=col,
            plwd=2 ,
            plty=1,
            cglcol="grey",
            cglty=1,
            caxislabels=seq(-maxValue,maxValue,maxValue/2),
            cglwd=1.2,
            axislabcol="blue",
            vlcex=0.8
)
dev.off()
