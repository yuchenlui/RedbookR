
library(survival)
library(survminer)
inputFile="input.txt"
outFile="survival.pdf"
var="Stage"

rt=read.table(inputFile, header=T, sep="\t", check.names=F)
rt=rt[,c("futime","fustat",var)]
colnames(rt)[3]="Type"
groupNum=length(levels(factor(rt[,"Type"])))

diff=survdiff(Surv(futime, fustat) ~Type,data = rt)
pValue=1-pchisq(diff$chisq,df=(groupNum-1))
if(pValue<0.001){
	pValue="p<0.001"
}else{
	pValue=paste0("p=",sprintf(".03f",pValue))
}
fit <- survfit(Surv(futime, fustat) ~ Type, data = rt)

surPlot=ggsurvplot(fit,
		           data=rt,
		           conf.int=F,
		           pval=pValue,
		           pval.size=5,
		           legend.labs=levels(factor(rt[,"Type"])),
		           legend.title=var,
		           xlab="Time(years)",
		           break.time.by = 1,
		           risk.table.title="",
		           risk.table=F,
		           risk.table.height=.25)
pdf(file=outFile,onefile = FALSE,width = 5,height =4.5)
print(surPlot)
dev.off()
