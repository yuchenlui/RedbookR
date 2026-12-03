
library(survival)
library(survminer)
inputFile="input.txt"
outFile="survival.pdf"
var1="VCAN"
var2="CXCR4"

rt=read.table(inputFile, header=T, sep="\t", check.names=F)

a=ifelse(rt[,var1]<median(rt[,var1]),paste0(var1," low"),paste0(var1," high"))
b=ifelse(rt[,var2]<median(rt[,var2]),paste0(var2," low"),paste0(var2," high"))
Type=paste(a,"+",b)
rt=cbind(rt,Type)

length=length(levels(factor(Type)))
diff=survdiff(Surv(futime, fustat) ~Type,data = rt)
pValue=1-pchisq(diff$chisq,df=length-1)
if(pValue<0.001){
	pValue="p<0.001"
}else{
	pValue=paste0("p=",sprintf("%.03f",pValue))
}
fit <- survfit(Surv(futime, fustat) ~ Type, data = rt)

surPlot=ggsurvplot(fit,
		           data=rt,
		           conf.int=F,
		           pval=pValue,
		           pval.size=5,
		           legend.labs=levels(factor(rt[,"Type"])),
		           legend.title="Type",
		           legend = "right",
		           xlab="Time(years)",
		           break.time.by = 1,
		           risk.table.title="",
		           risk.table=F,
		           risk.table.height=.25)
pdf(file=outFile,onefile = FALSE,width = 7.5,height =5)
print(surPlot)
dev.off()
