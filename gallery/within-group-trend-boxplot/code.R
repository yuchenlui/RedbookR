
library(ggplot2)
library(reshape2)
library(ggpmisc)

df <- read.table(file="data.txt",sep="\t",header=T,check.names=FALSE, row.names = 1)
df$Sample <- rownames(df)

df1 <- df[2:5]
df_zscore <-as.data.frame(scale(df1))
df_zscore$Sample <- rownames(df_zscore)
data <- merge(df[c(1,6)], df_zscore, by = "Sample")

data2 <- melt(data, id.vars = c("Sample", "Period"),
            measure.vars = c('ACE','Chao','Shannon', 'Simpson'))
data2$Period <- factor(data2$Period, levels = c("period1", "period2", "period3", "period4", "period5"))
data2$variable <- factor(data2$variable, levels = c("ACE", "Chao", "Shannon", "Simpson"))

data2$x <- rep(c(1:5, 7:11, 13:17, 19:23), each = 10)

df2 <- melt(df, id.vars = c("Sample", "Period"),
              measure.vars = c('ACE','Chao','Shannon', 'Simpson'))
df2$Period <- factor(df2$Period, levels = c("period1", "period2", "period3", "period4", "period5"))
df2$variable <- factor(df2$variable, levels = c("ACE", "Chao", "Shannon", "Simpson"))
ACE_results_matrix <- matrix(NA, nrow = 5, ncol = 5)
rownames(ACE_results_matrix) <- colnames(ACE_results_matrix) <- paste0("period", 1:5)

for (i in 1:5) {
  for (j in 1:5) {
    if (i == j) {
      next
    } else {
      x <- subset(df2, variable == "ACE" & Period == paste0("period", i))$value
      y <- subset(df2, variable == "ACE" & Period == paste0("period", j))$value

      result <- wilcox.test(x, y,exact = FALSE)

      p_value <- result$p.value

      ACE_results_matrix[i, j] <- p_value
    }
  }
}
ACE_results_matrix <- as.data.frame(ACE_results_matrix)
Chao_results_matrix <- matrix(NA, nrow = 5, ncol = 5)
rownames(Chao_results_matrix) <- colnames(Chao_results_matrix) <- paste0("period", 1:5)

for (i in 1:5) {
  for (j in 1:5) {
    if (i == j) {
      next
    } else {
      x <- subset(df2, variable == "Chao" & Period == paste0("period", i))$value
      y <- subset(df2, variable == "Chao" & Period == paste0("period", j))$value

      result <- wilcox.test(x, y,exact = FALSE)

      p_value <- result$p.value

      Chao_results_matrix[i, j] <- p_value
    }
  }
}
Chao_results_matrix <- as.data.frame(Chao_results_matrix)
Shannon_results_matrix <- matrix(NA, nrow = 5, ncol = 5)
rownames(Shannon_results_matrix) <- colnames(Shannon_results_matrix) <- paste0("period", 1:5)

for (i in 1:5) {
  for (j in 1:5) {
    if (i == j) {
      next
    } else {
      x <- subset(df2, variable == "Shannon" & Period == paste0("period", i))$value
      y <- subset(df2, variable == "Shannon" & Period == paste0("period", j))$value

      result <- wilcox.test(x, y,exact = FALSE)

      p_value <- result$p.value

      Shannon_results_matrix[i, j] <- p_value
    }
  }
}
Shannon_results_matrix <- as.data.frame(Shannon_results_matrix)
Simpson_results_matrix <- matrix(NA, nrow = 5, ncol = 5)
rownames(Simpson_results_matrix) <- colnames(Simpson_results_matrix) <- paste0("period", 1:5)

for (i in 1:5) {
  for (j in 1:5) {
    if (i == j) {
      next
    } else {
      x <- subset(df2, variable == "Simpson" & Period == paste0("period", i))$value
      y <- subset(df2, variable == "Simpson" & Period == paste0("period", j))$value

      result <- wilcox.test(x, y,exact = FALSE)

      p_value <- result$p.value

      Simpson_results_matrix[i, j] <- p_value
    }
  }
}
Simpson_results_matrix <- as.data.frame(Simpson_results_matrix)

ggplot()+
  geom_boxplot(data=data2[data2$variable=="ACE",],
               aes(x, value, fill = Period), outlier.color = NA)+
  geom_boxplot(data=data2[data2$variable=="Chao",],
               aes(x, value, fill = Period), outlier.color = NA)+
  geom_boxplot(data=data2[data2$variable=="Shannon",],
               aes(x, value, fill = Period), outlier.color = NA)+
  geom_boxplot(data=data2[data2$variable=="Simpson",],
               aes(x, value, fill = Period), outlier.color = NA)+
  geom_jitter(data=data2[data2$variable=="ACE",],
              aes(x, value, fill = Period),
              color = "grey30", size = 1.5, width = 0.3, shape = 21)+
  geom_jitter(data=data2[data2$variable=="Chao",],
              aes(x, value, fill = Period),
              color = "grey30", size = 1.5, width = 0.3, shape = 21)+
  geom_jitter(data=data2[data2$variable=="Shannon",],
              aes(x, value, fill = Period),
              color = "grey30", size = 1.5, width = 0.3, shape = 21)+
  geom_jitter(data=data2[data2$variable=="Simpson",],
              aes(x, value, fill = Period),
              color = "grey30", size = 1.5, width = 0.3, shape = 21)+
  geom_smooth(data=data2[data2$variable=="ACE",],
              aes(x, value),method = "lm", se=F,
              formula = y ~ x,linewidth = 0.8,
              linetype=1)+
  geom_smooth(data=data2[data2$variable=="Chao",],
              aes(x, value),method = "lm", se=F,
              formula = y ~ x, linewidth = 0.8,
              linetype=1)+
  geom_smooth(data=data2[data2$variable=="Shannon",],
              aes(x, value),method = "lm", se=F,
              formula = y ~ x,linewidth = 0.8,
              linetype=1)+
  geom_smooth(data=data2[data2$variable=="Simpson",],
              aes(x, value),method = "lm", se=F,
              formula = y ~ x,linewidth = 0.8,
              linetype=1)+
  stat_poly_eq(data=data2[data2$variable=="ACE",],
               aes(x, value, label = after_stat(p.value.label)),
               formula = y ~ x,
               parse = TRUE,label.x = 0.1, label.y = 0.1,size=4,
               color = "black")+
  stat_poly_eq(data=data2[data2$variable=="Chao",],
               aes(x, value, label = after_stat(p.value.label)),
               formula = y ~ x,
               parse = TRUE,label.x = 0.35, label.y = 0.1,size=4,
               color = "black")+
  stat_poly_eq(data=data2[data2$variable=="Shannon",],
               aes(x, value, label = after_stat(p.value.label)),
               formula = y ~ x,
               parse = TRUE,label.x = 0.65, label.y = 0.1,size=4,
               color = "black")+
  stat_poly_eq(data=data2[data2$variable=="Simpson",],
               aes(x, value, label = after_stat(p.value.label)),
               formula = y ~ x,
               parse = TRUE,label.x = 0.9, label.y = 0.1,size=4,
               color = "black")+
  geom_segment(data=data2,aes(x=1,xend=5,y=-2.2,yend=-2.2),
               color="black",linewidth=0.6)+
  geom_segment(data=data2,aes(x=7,xend=11,y=-2.2,yend=-2.2),
               color="black",linewidth=0.6)+
  geom_segment(data=data2,aes(x=13,xend=17,y=-2.2,yend=-2.2),
               color="black",linewidth=0.6)+
  geom_segment(data=data2,aes(x=19,xend=23,y=-2.2,yend=-2.2),
               color="black",linewidth=0.6)+
  geom_segment(data=data2,aes(x=1,xend=2,y=0.3,yend=0.3),
               color="black",linewidth=0.6)+
  annotate("text", x = 1.5 , y = 0.4,label = "*", size= 5,color = "black")+
  geom_segment(data=data2,aes(x=4,xend=5,y=2.3,yend=2.3),
               color="black",linewidth=0.6)+
  annotate("text", x = 4.5 , y = 2.4,label = "*", size= 5,color = "black")+
  geom_segment(data=data2,aes(x=7, xend=8, y=-0.3,yend=-0.3),
               color="black",linewidth=0.6)+
  annotate("text", x = 7.5 , y = 0,label = "**", size= 5,color = "black")+
  geom_segment(data=data2,aes(x=9,xend=10,y=1.5,yend=1.5),
               color="black",linewidth=0.6)+
  annotate("text", x = 9.5 , y = 1.6,label = "*", size= 5,color = "black")+
  geom_segment(data=data2,aes(x=16,xend=17,y=2,yend=2),
               color="black",linewidth=0.6)+
  annotate("text", x = 16.5 , y = 2.1,label = "**", size= 5,color = "black")+
  geom_segment(data=data2,aes(x=21,xend=22,y=1,yend=1),
               color="black",linewidth=0.6)+
  annotate("text", x = 21.5 , y = 1.1,label = "**", size= 5,color = "black")+
  scale_x_continuous(breaks = c(3,9,15,21),
                     labels = c("ACE", "Chao", "Shannon", "Simpson"))+
  scale_y_continuous(limits = c(-2.8, 2.5))+
  labs(x=NULL,y="Alpha diversity index")+
  geom_vline(xintercept = 6, linetype = 2, color = "black",linewidth=0.8)+
  geom_vline(xintercept = 12, linetype = 2, color = "black",linewidth=0.8)+
  geom_vline(xintercept = 18, linetype = 2, color = "black",linewidth=0.8)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1, size = 12),
        axis.text.y = element_text(size = 12),
        axis.title = element_text(size = 14),
        legend.position = c(0.95,0.8),
        legend.background = element_blank())+
  scale_fill_manual(values = c("#ff3c41","#fbb034","#fcd000","#47cf73","#0ebeff"))
