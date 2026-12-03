
library(ggplot2)
library(ggalluvial)

data <- read.table("data.txt",header = T, check.names = F)

df <- to_lodes_form(data[,1:ncol(data)],
                           axes = 1:ncol(data),
                           id = "value")
print(df)

col<- rep(c('#2e1f54', '#52057f', '#bf033b', '#f00a36',
            '#ed3b21', '#ff6908', '#ffc719','#598c14',
            '#335238', '#4a8594', '#051736', '#dbe0e3'), 3)

pdf("test.pdf",width = 8, height = 6)
ggplot(df, aes(x = x, fill=stratum, label=stratum,
               stratum = stratum, alluvium  = value))+
  geom_flow(width = 0.3,
            curve_type = "sigmoid",
            alpha = 0.5,
            color = 'white',
            size = 0.1)+
  geom_stratum(width = 0.28)+
  geom_text(stat = 'stratum', size = 2, color = 'black')+
  scale_fill_manual(values = col)+
  theme_void()+
  theme(axis.line=element_line(linetype=1,color="grey",size=1.5),
        plot.title = element_text(size=15,hjust = 0.5),
        legend.position = 'none')
dev.off()
