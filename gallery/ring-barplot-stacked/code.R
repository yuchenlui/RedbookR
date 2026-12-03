
library(ggplot2)
library(dplyr)
library(reshape2)
library(plyr)

df <- read.table("data.txt", header = 1, check.names = F, sep = "\t")

df2 <- df[order(abs(df$value1),decreasing=F),]
df2$x <- 1:9
df2 %>%
  ggplot(aes(x, value1))+
  geom_col(aes(fill = group))+
  coord_polar(theta = 'y')+
  scale_x_continuous(limits = c(-2,9.5))+
  scale_y_continuous(limits = c(0,130))+
  geom_text(aes(x = x, y = 0, label = sample, color = group),
            hjust = 1, size = 3.5, show.legend = F)+
  geom_text(aes(x = x, y = ifelse(x>4, value1+1, value1+3),
                label = value1, color = group),
            size = 3.5, show.legend = F)+
  theme_void()+
  theme(legend.position = c(0.2,0.78),
        legend.text = element_text(size = 10),
        legend.title = element_text(size = 14, color = "red"))+
  guides(fill=guide_legend(ncol = 1, keywidth=1.5, keyheight=1.2))+
  scale_fill_manual(values = c("#ec1c24","#fdbd10","#0066b2","#ed7902"))+
  scale_color_manual(values = c("#ec1c24","#fdbd10","#0066b2","#ed7902"))

df3 <- melt(df, id.vars = c("sample","group"),
            measure.vars = c('value1','value2','value3',
                             'value4','value5'))
df3$group <- factor(df3$group,levels = c("groupA","groupB","groupC","groupD"))
df4 <- df3 %>%
  select(sample,value) %>%
  group_by(sample) %>%
  summarise_all(sum)
df4 <- df4[order(abs(df4$value),decreasing=F),]
df4$x <- 1:9
df3$sample <- factor(df3$sample,levels = df4$sample)
df3 <- left_join(df3, df4[c(1,3)], by = "sample")
df3 %>%
  ggplot(aes(x, value))+
  geom_col(aes(fill = variable))+
  coord_polar(theta = 'y')+
  scale_x_continuous(limits = c(-2,9.5))+
  scale_y_continuous(limits = c(0,500))+
  geom_text(data = df4, aes(x = x, y = 0, label = sample),
            hjust = 1, size = 3.5, show.legend = F)+
  theme_void()+
  theme(legend.position = c(0.2,0.78),
        legend.text = element_text(size = 10),
        legend.title = element_text(size = 14, color = "red"))+
  guides(fill=guide_legend(ncol = 1, keywidth=1.3, keyheight=1))+
  scale_fill_manual(values = c("#ec1c24","#fdbd10","#0066b2","#ed7902","#acc236"))

df5 <- ddply(df3, 'sample', transform, percent_con = value/sum(value)*100)
df5 %>%
  ggplot(aes(x, percent_con))+
  geom_col(aes(fill = variable))+
  coord_polar(theta = 'y')+
  scale_x_continuous(limits = c(-2,9.5))+
  scale_y_continuous(limits = c(0,130))+
  geom_text(data = df4, aes(x = x, y = 0, label = sample),
            hjust = 1, size = 3.5, show.legend = F)+
  theme_void()+
  theme(legend.position = c(0.2,0.78),
        legend.text = element_text(size = 10),
        legend.title = element_text(size = 14, color = "red"))+
  guides(fill=guide_legend(ncol = 1, keywidth=1.3, keyheight=1))+
  scale_fill_manual(values = c("#ec1c24","#fdbd10","#0066b2","#ed7902","#acc236"))
