
library(ggplot2)
inputFile="input.txt"
outFile="bubble.pdf"

rt = read.table(inputFile, header=T, sep="\t", check.names=F)

labels=rt[order(rt$Ratio),"Term"]
rt$Term = factor(rt$Term,levels=labels)

p = ggplot(rt,aes(Ratio, Term)) +
    geom_point(aes(size=Count, color=FDR))
p1 = p +
     scale_colour_gradient(low="red",high="blue") +
     labs(color="FDR",size="Count",x="Gene ratio",y="Term")+
     theme(axis.text.x=element_text(color="black", size=10),axis.text.y=element_text(color="black", size=10)) +
     theme_bw()
ggsave(outFile, width=7, height=5)
