
library (pheatmap)
df <- read.table(file="data.txt",sep="\t",row.names = 1, header=T,check.names=FALSE)
head(df)[1:5,]
df1 <-df[apply(df,1,var)!=0,]
df_zscore <-as.data.frame(t(apply(df1,1,scale)))
colnames(df_zscore)<- colnames(df)
pheatmap(df_zscore,
         angle_col = "45",
         cellwidth=25, cellheight=8,
         treeheight_col = 15)
pheatmap(df_zscore,
         angle_col = "45",
         cellwidth=25, cellheight=8,
         treeheight_col = 15,
         color=colorRampPalette(c("#3952a2","black","#f5ea14"))(100))
annotation_col<- data.frame( "Treatment" = c("Saline","Saline","Saline","Cocaine","Saline",
                                           "LSD","LSD","LSD","LSD","Saline",
                                           "Saline","Saline","MDMA","MDMA","MDMA",
                                           "Ketamine","Ketamine","Ketamine","Ketamine","Ketamine"),
                            "Batch" = c("1","1","1","1","2",
                                       "1","2","3","2","1",
                                       "2","2","2","1","2",
                                       "1","3","3","3","3"),
                             "Post_treatment" = c("48 h","2 wk","2 wk","48 h","48 h",
                                                "48 h","2 wk","48 h","48 h","2 wk",
                                                "48 h","2 wk","2 wk","2 wk","2 wk",
                                                "2 wk","48 h","48 h","48 h","48 h"),
                            "Critical_period" = c("Closed","Closed","Closed","Closed","Closed",
                                                   "Closed","Closed","Closed","Closed","Open",
                                                   "Open","Open","Open","Open","Open",
                                                   "Open","Open","Open","Open","Open"))
rownames(annotation_col) = colnames(df_zscore)
colors  <-  list("Treatment" = c(Saline = "#000000", Cocaine = "#575757",LSD = "#e79600",MDMA="#a42422",Ketamine="#c53a8e"),
                 "Batch" = c( "1"= "#3953a3", "2" = "#ef4a4a", "3" = "#009848"),
                 "Post_treatment" = c("48 h"="#64838c","2 wk"="#2c3a3e"),
                 "Critical_period" = c(Closed="#94c83d",Open="#4e2469"))
pheatmap(df_zscore,
         angle_col = "45",
         cellwidth=25, cellheight=8,
         treeheight_col = 15,
         color=colorRampPalette(c("#3952a2","black","#f5ea14"))(100),
         annotation_col = annotation_col,
         annotation_colors = colors,
         show_colnames = F)
pheatmap(df_zscore,
         angle_col = "45",
         cellwidth=25, cellheight=8,
         treeheight_col = 15,
         color=colorRampPalette(c("#3952a2","black","#f5ea14"))(100),
         annotation_col = annotation_col,
         annotation_colors = colors,
         show_colnames = F,
         fontsize_row=9, fontsize=12,
         labels_row = as.expression(lapply(rownames(df_zscore),function(x) bquote(italic(.(x))))),
         filename = "heatmap.pdf")
