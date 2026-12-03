
library(ggplot2)
library(reshape2)
library(dplyr)

df <- data.frame(
  group = c("A", "B", "C","D","F"),
  value1 = c(10, 20, 30, 20, 15),
  value2 = c(15, 25, 35, 15, 20)
)
df1 <- melt(df)
df1$sd <- c(1,2,3,2.5,1,1,2,3,2,1.5)
df1 <- df1 %>%
  group_by(group) %>%
  mutate(xx=cumsum(value))
df1$variable <- factor(df1$variable,levels = c("value2","value1"))
ggplot(df1, aes( x = group,y=value,fill = variable))+
  geom_col(position = 'stack', width = 0.6)+
  geom_errorbar(aes(ymin=xx-sd,ymax=xx+sd),
                width=0.1,linewidth=0.8)+
  scale_y_continuous(expand = c(0,0),limits = c(0,70))+
  labs(x=NULL,y=NULL)+
  theme_bw()+
  theme(panel.grid = element_blank(),
        legend.position = c(0.92,0.88),
        legend.background = element_blank())+
  scale_fill_manual(values = c("#0099cc","#ff9933"))
