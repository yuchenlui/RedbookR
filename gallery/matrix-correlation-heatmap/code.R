
library(psych)
library(circlize)
df1 <- read.table("otu.txt",sep="\t",header = T,row.names = 1,check.names = F)
df1 <- as.data.frame(t(df1))
df2 <- read.table("data.txt",sep="\t",header = T,row.names = 1,check.names = F)

data <- corr.test(df1,df2,use = "pairwise",
                  method="spearman",
                  adjust="BH",
                  alpha=0.05,
                  minlength=3)
df_p <- data$p.adj
df_r <- data$r
df_r[abs(df_r)<0.3] = 0
df_r <- t(df_r)
library(pheatmap)
pheatmap(df_r,
         angle_col = "45",
         cellwidth=12, cellheight=17,
         cluster_rows=F, treeheight_col = 30,
         fontsize=5,
         color = colorRampPalette(c("navy", "white", "firebrick3"))(50))

library(ComplexHeatmap)
col_fun <- colorRamp2(
  c(-1, 0, 1),
  c("navy", "white", "firebrick3"))
col <- col_fun(seq(-1, 1))
Heatmap(df_r,
        col = col,
        rect_gp = gpar(col = "white", lwd = 1),
        row_names_side = "right",
        clustering_distance_columns = "euclidean",
        heatmap_legend_param = list(
          title = NULL,
          legend_height = unit(4, "cm"),
          title_position = "lefttop-rot"),
        row_names_centered = F,
        column_names_centered = F,
        row_names_rot = 0,
        column_names_rot = 45,
        row_names_gp = gpar(
          col = "black",
          fontsize = 8
        ),
        column_names_gp = gpar(
          col = "black",
          fontsize = 8
        ),
        width = unit(25, "cm"),
        height = unit(17, "cm"),
        cell_fun = function(j, i, x, y, width, height, fill) {
          if(df_r[i, j] >= 0.5 |df_r[i, j] <= -0.5)
            grid.text(sprintf("*", df_r[i, j]), x, y, gp = gpar(fontsize = 15))
        }
)
