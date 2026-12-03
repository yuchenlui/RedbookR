
library(wordcloud2)

df1<-demoFreq
df2<-demoFreqC
wordcloud2(df2,
           size=1.5,
           fontFamily = 'Segoe UI',
           fontWeight = 'bold',
           color='random-light',
           backgroundColor="black"
           )
wordcloud2(df1, size = 2, minRotation = -pi/6, maxRotation = -pi/6,
           rotateRatio = 0.5)

wordcloud2(df1,size=1.5,color='random-light',backgroundColor="black",
           shape = 'star')
wordcloud2(df1,size=1.5,color='random-light',backgroundColor="black",
           shape = 'circle')
wordcloud2(df1,size=1.5,color='random-light',backgroundColor="black",
           shape = 'cardioid')
wordcloud2(df1,size=1.5,color='random-light',backgroundColor="black",
           shape = 'diamond')
wordcloud2(df1,size=1.5,color='random-light',backgroundColor="black",
           shape = 'triangle-forward')
wordcloud2(df1,size=1.5,color='random-light',backgroundColor="black",
           shape = 'triangle')
wordcloud2(df1,size=1.5,color='random-light',backgroundColor="black",
           shape = 'pentagon')
