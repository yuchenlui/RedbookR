
library(ggtree)
library(ggtreeExtra)
library(ggnewscale)
library(ggplot2)

df_tree <- read.tree(text='((((A_1:1,A_2:1,A_3:3,A_4:2,A_5:1,A_6:6,A_7:4,A_8:5):3,(C_1:3,C_2:2,C_3:3,C_4:1,C_5:3,C_6:4,C_7:6,C_8:5):1):2,(B_1:4,B_2:1,B_3:3,B_4:2,B_5:1,B_6:1,B_7:2,B_8:5):2):4,(D_1:2,D_2:1,D_3:5,D_4:3,D_5:4,D_6:1,D_7:5,D_8:7):5):3;')

sample <- list(A=c("A_1","A_2","A_3","A_4","A_5","A_6","A_7","A_8"),
               B=c("B_1","B_2","B_3","B_4","B_5","B_6","B_7","B_8"),
               C=c("C_1","C_2","C_3","C_4","C_5","C_6","C_7","C_8"),
               D=c("D_1","D_2","D_3","D_4","D_5","D_6","D_7","D_8"))
tree<-groupOTU(df_tree,sample)

df_label <- c("A_6",
             "D_8",
             "C_7",
             "B_8")

df_group <- data.frame(
  sample=c("A_1","A_2","A_3","A_4","A_5","A_6","A_7","A_8",
           "B_1","B_2","B_3","B_4","B_5","B_6","B_7","B_8",
           "C_1","C_2","C_3","C_4","C_5","C_6","C_7","C_8",
           "D_1","D_2","D_3","D_4","D_5","D_6","D_7","D_8"),
  group=rep(c("A","B","C","D"),each=8),
  G=rep(c('group1','group2','group3','group4'),each=3,len=32),
  group2=sample(-50:50, 32, replace = FALSE)
)
df_group$G2 <-ifelse(df_group$group2>0,"Yes","No")

ggtree(tree,
       aes(color=group),
       layout="fan",
       open.angle=180,
       linewidth=0.6,
       show.legend = F)+
  geom_tiplab(aes(color = label %in% df_label),
              size=3.5,
              align = T,
              linetype = 3,linewidth = 0.4,offset = 12.5,show.legend = F)+
  scale_color_manual(values=c("black","#1aafd0","#6a67ce","#ffb900","#fc636b","#aeb6b8","#e53238"))+
  new_scale_fill() +
  geom_fruit(
    data=df_group,
    geom=geom_tile,
    mapping=aes(y=sample, fill=G),
    color="grey10",
    width=1.2,
    offset=0.1)+
  scale_fill_manual(
    values=c("#4285f4", "#34a853", "#fbbc05","#ea4335"),
    guide=guide_legend(keywidth=1, keyheight=1, order=2),
    name="Note01")+
  new_scale_fill() +
  geom_fruit(
    data=df_group,
    geom = geom_col,
    mapping = aes(x = group2,y=sample,fill=G2),
    offset = 0.4,
    pwidth = 0.4,
    width=0.8)+
  scale_fill_manual(
    values=c("Yes"="#4b1702",
             "No"="#8f9696"),
    guide=guide_legend(keywidth=1, keyheight=1, order=1),
    name="Note02")+
  theme(legend.position = "top")
