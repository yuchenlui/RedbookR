
library(VennDiagram)
library (venn)
library( RColorBrewer)
library(ggplot2)
library(ggprism)
data <- read.table(file="otu.txt",sep="\t",header=T,check.names=FALSE,row.names = 1)
head(data)
df <- data.frame(A=rowSums(data[,c(1:3)]),
                 B=rowSums(data[,c(4:6)]),
                 C=rowSums(data[,c(7:9)]),
                 D=rowSums(data[,c(10:12)]))
head(df)
df1 <- list()
for (i in 1:length(colnames(df))){
  group<- colnames(df)[i]
  df1[[group]] <- rownames(df)[which(df[,i]!= 0)]
}
venn(df1,
     zcolor=c('red','yellow','blue','green'),
     opacity = 0.6,
     box=F,
     sncs=1.5,
     ilcs=0.8)
df2<-df
df2[df2>0]=1
df3<-rbind(df2,Total=colSums(df2))
df4<-as.data.frame(t(df3[3010,]))
df4$group<-rownames(df4)
ggplot(df4,aes(x =group, y = Total)) +
  geom_col(aes(fill=group),width = 0.8,alpha=0.6)+
  geom_text(aes(label=Total, y=Total+20), position=position_dodge(0.9), vjust=0)+
  labs(x = NULL, y = NULL)+
  theme_prism(palette = "candy_bright",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_y_continuous(expand = c(0,0),limits = c(0,1500))+
  theme(legend.position = "none")+
  scale_fill_manual(values = c('red','yellow','blue','green'))

df_inter <- get.venn.partitions(df1)
for (i in 1:nrow(df_inter)) df_inter[i,'values'] <- paste(df_inter[[i,'..values..']],
                                                          collapse = ', ')
df_inter<-df_inter[-c(5, 6)]
write.table(df_inter, 'df_Venn.txt', row.names = FALSE, sep = '\t', quote = FALSE)
