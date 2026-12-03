
library(ggplot2)
library(Hmisc)
library(randomForest)
library(reshape2)
library(caret)
library(aplot)
library(compositions)
library(magrittr)

otu <- read.table("otu.txt",sep="\t", row.names = 1, header = T, check.names = F)
env <- read.table("env.txt",sep="\t",row.names = 1, header = T, check.names = F)

OTU <- as.data.frame(t(otu[1:20,]))
OTU$sample <- rownames(OTU)
env$sample <- rownames(env)
df <- merge(OTU,env,by="sample")
data <- rcorr(as.matrix(df[2:31]),type="spear")
df_r<-data$r
df_p<-data$P
df_r<-as.data.frame(df_r[1:20,21:30])
df_p<-as.data.frame(df_p[1:20,21:30])
df_r$OTUID <- rownames(df_r)
df_R <- melt(df_r, id = 'OTUID')
df_R$OTUID <- factor(df_R$OTUID, levels = df_r$OTUID)
set.seed(2023)
trains <- createDataPartition(y = df$pH,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("pH ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
form_reg
pH <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
pH
pH$importance
varImpPlot(pH,main = "Variable Importance plot")

trains <- createDataPartition(y = df$N_P,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("N_P ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
N_P <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
N_P
trains <- createDataPartition(y = df$C_N,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("C_N ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
C_N<- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
C_N
trains <- createDataPartition(y = df$AK,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("AK ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
AK <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
AK
trains <- createDataPartition(y = df$AP,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("AP ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
AP <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
AP
trains <- createDataPartition(y = df$AN,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("AN ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
AN <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
AN
trains <- createDataPartition(y = df$TK,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("TK ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
TK <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
TK
trains <- createDataPartition(y = df$TP,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("TP ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
TP <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
TP
trains <- createDataPartition(y = df$TN,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("TN ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
TN <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
TN
trains <- createDataPartition(y = df$SOM,p=0.70,list = F)
traindata <- df[trains,]
testdata <- df[-trains,]
form_reg <- as.formula(paste0("SOM ~",
                              paste(colnames(traindata)[2:21],collapse = "+")))
SOM <- randomForest(form_reg, data=traindata, importance = TRUE, ntree = 500)
SOM

df_EV <- read.table("Explained variation(%).txt",sep="\t", header = T, check.names = F)
df_EV$env <- factor(df_EV$env, levels = df_EV$env)
df_Importance <-as.data.frame(pH$importance)
df_Importance <- df_Importance[-2]
colnames(df_Importance) <- "pH"
df_Importance$N_P <- N_P$importance[1:20]
df_Importance$C_N <- C_N$importance[1:20]
df_Importance$AK <- AK$importance[1:20]
df_Importance$AP <- AP$importance[1:20]
df_Importance$AN <- AN$importance[1:20]
df_Importance$TK <- TK$importance[1:20]
df_Importance$TP <- TP$importance[1:20]
df_Importance$TN <- TN$importance[1:20]
df_Importance$SOM <- SOM$importance[1:20]
df_Importance[df_Importance<0] <- 0
df_Importance[is.na(df_Importance<0)] <- 0
df_Importance$OTUID <- rownames(df_Importance)
write.csv(df_Importance,file = "Importance(%).CSV")
df_Importance2 <- melt(df_Importance, id = 'OTUID')

p1 <- ggplot(df_R, aes(variable, OTUID))+
  geom_tile(aes(fill=value), color = "grey90")+
  geom_point(data=df_Importance2[df_Importance2$value>0,], aes(variable, OTUID, size = value), shape = 1)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        axis.text.y = element_text(size=10, color = "black"),
        axis.text.x = element_text(size=10, color = "black", angle = 45, hjust = 1, vjust = 1))+
  labs(x = NULL, y = NULL, fill = "Correlation", size = "Importance(%)")+
  scale_fill_gradientn(limit = c(-1, 1), colors = c('#2D6DB1', 'white', '#DC1623'))+
  scale_size_continuous(range = c(2,7))
p1
p2 <- ggplot(df_EV, aes(env, `Explained variation(%)`))+
  geom_col(fill = "#ff9c2a")+
  theme_classic()+
  theme(axis.text.y = element_text(size=9, color = "black"),
        axis.text.x = element_blank(),
        axis.ticks.x = element_blank(),
        axis.title.y = element_text(size=10, color = "black"))+
  labs(x = NULL, y = "Explained variation(%)")+
  scale_y_continuous(expand = c(0,0))
p2

p1%>%insert_top(p2, height = 0.3)
