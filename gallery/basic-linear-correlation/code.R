
A<-c(55,58,62,75,69,59,55,66,88,69,47,58,75,68,64)
B<-c(100,102,105,115,109,105,101,110,125,104,95,102,120,116,109)
data <- data.frame(A,B)
cor.test(A,B,data=data)
df_cor<-lm(B~A,data=data)
summary(df_cor)

 plot(A, B,
     xlab = "株高", ylab = "根毛数量",
     pch = 16, frame = T)
abline(lm(B ~ A), col = "red")

library(ggplot2)
library(ggprism)

p1<-ggplot(data,aes(x=A,y=B,color="orange"))+
  theme_bw()+
  geom_point(size=3,shape=16)+
  theme(panel.grid = element_blank())+
  labs(x="株高",y="根毛数量")+
  geom_smooth(method='lm', se=FALSE, color='turquoise4')+
  geom_text(aes(x=55,y=124,label="R^2=0.88\ny=0.75x+58.96"),
            color="red",family = "serif",fontface = "plain",size = 5)+
  theme_prism(palette = "candy_bright",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_fill_prism(palette = "candy_bright")+
  theme(legend.position = 'none')
p1

par(mfrow=c(2,2))
plot(df_cor)
data2<-data[c(-10,-13,-14),]
cor.test(A,B,data=data2)
df_cor2<-lm(B~A,data=data2)
summary(df_cor2)
p2<-ggplot(data2,aes(x=A,y=B,color="orange"))+
  theme_bw()+
  geom_point(size=3,shape=16)+
  theme(panel.grid = element_blank())+
  labs(x="株高",y="根毛数量")+
  geom_smooth(method='lm', se=FALSE, color='turquoise4')+
  geom_text(aes(x=55,y=124,label="R^2=0.98\ny=0.73x+60.47"),
            color="red",family = "serif",fontface = "plain",size = 5)+
  theme_prism(palette = "candy_bright",
              base_fontface = "plain",
              base_family = "serif",
              base_size = 16,
              base_line_size = 0.8,
              axis_text_angle = 45)+
  scale_fill_prism(palette = "candy_bright")+
  theme(legend.position = 'none')

p2
p2+geom_point(aes(x=69,y=104),shape=8,color="red",size=3)+
  geom_point(aes(x=75,y=120),shape=8,color="red",size=3)+
  geom_point(aes(x=68,y=116),shape=8,color="red",size=3)
