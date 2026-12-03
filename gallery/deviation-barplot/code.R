
library(ggpubr)
inputFile="input.txt"
outFile="Deviation.pdf"

rt=read.table(inputFile,sep="\t",header=T,check.names=F)
x=colnames(rt)[1]
y=colnames(rt)[2]
colnames(rt)=c("Name","Value")
rt$Regulate=factor(ifelse(rt$Value<0, "Down", "Up"), levels = c("Up", "Down"))

pdf(file=outFile,width=6,height=5)
ggbarplot(rt, x="Name", y="Value", fill = "Regulate", color = "white",
          palette = "jco",
          sort.val = "desc", sort.by.groups = FALSE,
          x.text.angle=90,
          xlab = x, ylab = y,
          legend.title="Regulate", rotate=TRUE, ggtheme = theme_minimal())
dev.off()
