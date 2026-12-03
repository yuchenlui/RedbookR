
library(ggplot2)
library(reshape)
library(ggalluvial)
library(ggprism)

df<-data.frame(samples=c('a','b','c','d','e'),
               A=c(0.3,0.25,0.1,0.2,0.15),
               B=c(0.6,0.1,0.05,0.2,0.05),
               C=c(0.4,0.2,0.1,0.15,0.15),
               D=c(0.1,0.2,0.3,0.3,0.1),
               E=c(0.3,0.25,0.1,0.2,0.15),
               F=c(0.6,0.1,0.05,0.2,0.05),
               G=c(0.4,0.2,0.1,0.15,0.15),
               H=c(0.1,0.2,0.3,0.3,0.1),
               I=c(0.3,0.25,0.1,0.2,0.15),
               J=c(0.6,0.1,0.05,0.2,0.05),
               K=c(0.4,0.2,0.1,0.15,0.15),
               L=c(0.1,0.2,0.3,0.3,0.1))
df1 <- melt(df,id.vars = 'samples')
names(df1)[1:2] <- c("group","X")

p1 <- ggplot(df1, aes( x = X,y=100 * value,fill = group,
                 stratum = group, alluvium = group))+
  geom_stratum(width = 0.9, color='white')+
  geom_alluvium(alpha = 0.3,
                width = 0.9,
                color='white',
                size = 1,
                curve_type = "linear")+
  scale_y_continuous(expand = c(0,0))+
  labs(x=NULL,y="Relative Abundance(%)",
       fill="group")+
  scale_fill_prism(palette = "summer")+
  theme_light()+
  theme(legend.position = 'none')+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=12),
        legend.text = element_text(color='#333c41',size=12))
p1

p2 <- ggplot(df1, aes( x = X,y=100 * value,fill = group,
                       stratum = group, alluvium = group))+
  geom_alluvium(curve_type = "sine",
                alpha=1)+
  scale_y_continuous(expand = c(0,0))+
  labs(x=NULL,y=NULL,
       fill="group")+
  scale_fill_prism(palette = "summer")+
  theme_minimal()+
  theme(legend.position = 'right')+
  theme(panel.grid=element_blank(),
        axis.text=element_text(color='#333c41',size=12),
        legend.text = element_text(color='#333c41',size=12),
        axis.text.y = element_blank())
p2
cowplot::plot_grid(p1,p2,ncol = 2)
