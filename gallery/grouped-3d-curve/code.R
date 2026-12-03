
library(scatterplot3d)
library(reshape2)

df <- read.table("data.txt",header = T, check.names = F)

df1 <- melt(df, id.vars = c("Wavelength"),
            measure.vars = c('Amplitude_1','Amplitude_2','Amplitude_3',
                             'Amplitude_4','Amplitude_5','Amplitude_6','Amplitude_7'))
df1$y <- rep(c(0.5,1.5,2.5,3.5,4.5,5.5,6.5),each = 512)

p <- scatterplot3d(x=df1$Wavelength[1:512], y=df1$y[1:512], z=df1$value[1:512],
                   type = 'l',
                   lwd=2,
                   scale.y=0.9,
                   color = "#0099e5",
                   y.ticklabs=c("",'Amplitude_1','Amplitude_2','Amplitude_3',
                                'Amplitude_4','Amplitude_5','Amplitude_6',
                                'Amplitude_7'),
                   xlim = c(min(df1$Wavelength),max(df1$Wavelength)),
                   ylim = c(0, 7),zlim=c(0,2500),
                   y.axis.offset=0.5,
                   box = F,
                   grid = T,
                   angle = 40,
                   xlab = paste0(colnames(df1)[1]," (nm)"),
                   ylab = '', zlab = 'Amplitude (mV)'
                   )

p$points3d(df1$Wavelength[513:1024], df1$y[513:1024], df1$value[513:1024],
           type = 'l',col="#0099e5",lwd=2)
p$points3d(df1$Wavelength[1025:1536], df1$y[1025:1536], df1$value[1025:1536],
           type = 'l',col="#ff4c4c",lwd=2)
p$points3d(df1$Wavelength[1537:2048], df1$y[1537:2048], df1$value[1537:2048],
           type = 'l',col="#ff4c4c",lwd=2)
p$points3d(df1$Wavelength[2049:2560], df1$y[2049:2560], df1$value[2049:2560],
           type = 'l',col="#34bf49",lwd=2)
p$points3d(df1$Wavelength[2561:3072], df1$y[2561:3072], df1$value[2561:3072],
           type = 'l',col="#34bf49",lwd=2)
p$points3d(df1$Wavelength[3073:3584], df1$y[3073:3584], df1$value[3073:3584],
           type = 'l',col="#7d3f98",lwd=2)

legend('topright',c('groupA','groupB','groupC','groupD'),
       col=c("#0099e5","#ff4c4c","#34bf49","#7d3f98"),
       lty=1,bty = 'n',lwd=2)

colors <- c("#0099e5","#0099e5", "#ff4c4c", "#ff4c4c","#34bf49","#34bf49","#7d3f98")
colors <- colors[df1$variable]
p1 <- scatterplot3d(x=df1$Wavelength, y=df1$y, z=df1$value,
                    pch = 16,
                    color = colors,
                    cex.symbols = 0.5,
                    scale.y=0.9,
                    y.ticklabs=c("",'Amplitude_1','Amplitude_2','Amplitude_3',
                                 'Amplitude_4','Amplitude_5','Amplitude_6',
                                 'Amplitude_7'),
                    xlim = c(min(df1$Wavelength),max(df1$Wavelength)),
                    ylim = c(0, 7),zlim=c(0,2500),
                    y.axis.offset=0.5,
                    box = F,
                    grid = F,
                    angle = 40,
                    xlab = paste0(colnames(df1)[1]," (nm)"),
                    ylab = '', zlab = 'Amplitude (mV)'
)
legend('topright',c('groupA','groupB','groupC','groupD'),
       col=c("#0099e5","#ff4c4c","#34bf49","#7d3f98"),
       lty=1,bty = 'n',lwd=2)
