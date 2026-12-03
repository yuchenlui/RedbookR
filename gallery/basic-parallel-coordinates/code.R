
library(GGally)
library(ggthemes)
library(ggprism)
library(scagnostics)
df<- iris

p1<-ggparcoord(df,
           columns = 1:4,
           scale="globalminmax",
           groupColumn = "Species",
           order = "anyClass",
           showPoints = T,
           title = "Parallel Coordinates chart",
           alphaLines = 0.5) +
  theme_pander()+
  theme(plot.title = element_text(size=10))+
  scale_color_prism(palette = "candy_bright")
p1

p2<-ggparcoord(df,
               columns = 1:4,
               groupColumn = "Species",
               order = "Outlying",
               showPoints = T,
               title = "Parallel Coordinates chart",
               scale="uniminmax",
               alphaLines = 0.5) +
  theme_pander()+
  theme(plot.title = element_text(size=10))+
  scale_color_prism(palette = "neon")
p2

p3<-ggparcoord(df,
               columns = 1:4,
               groupColumn = "Species",
               order = "Clumpy",
               showPoints = T,
               title = "Parallel Coordinates chart",
               scale="std",
               alphaLines = 0.5) +
  theme_pander()+
  theme(plot.title = element_text(size=10))+
  scale_color_prism(palette = "autumn_leaves")
p3

p4<-ggparcoord(df,
               columns = 1:4,
               groupColumn = "Species",
               order = "Sparse",
               showPoints = T,
               title = "Parallel Coordinates chart",
               scale="center",
               alphaLines = 0.5) +
  theme_pander()+
  theme(plot.title = element_text(size=10))+
  scale_color_prism(palette = "sunny_garden")
p4

cowplot::plot_grid(p1,p2,p3,p4,ncol=2)

ggparcoord(df,
           columns = 1:4,
           scale="globalminmax",
           groupColumn = "Species",
           showPoints = T,
           title = "Parallel Coordinates chart",
           alphaLines = 0.5,
           boxplot = T) +
  theme_map()+
  theme(plot.title = element_text(size=10))+
  scale_color_prism(palette = "candy_bright")

p1+facet_wrap(~Species)
p2+facet_wrap(~Species)
p3+facet_wrap(~Species)
p4+facet_wrap(~Species)
