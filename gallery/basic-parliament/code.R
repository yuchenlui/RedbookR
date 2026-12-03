
library(ggparliament)
library(tidyverse)

df<-election_data %>%
  filter(country == "Russia" & year == 2016)
df1 <- parliament_data(election_data = df,
                                 type = "semicircle",
                                 parl_rows = 10,
                                 party_seats = df$seats)
df2 <- parliament_data(election_data = df,
                       type = "circle",
                       parl_rows = 10,
                       party_seats = df$seats)
df3 <- parliament_data(election_data = df,
                       type = "classroom",
                       parl_rows = 11,
                       party_seats = df$seats)
df4 <- parliament_data(election_data = df,
                       type = "horseshoe",
                       parl_rows = 10,
                       party_seats = df$seats)
ggplot(df1, aes(x = x, y = y, colour = party_short)) +
  geom_parliament_seats() +
  geom_highlight_government(government == 1) +
  geom_parliament_bar(colour = colour, party = party_long, label = TRUE) +
  draw_majoritythreshold(n = 225, label = TRUE, type = "semicircle") +
  theme_ggparliament() +
  labs(title = "R") +
  scale_colour_manual(values = df1$colour,
                      limits = df1$party_short) +
  draw_partylabels(type = "semicircle",
                   party_names = party_long,
                   party_seats = seats,
                   party_colours = colour)+
  draw_totalseats(n = 450, type = "semicircle")

ggplot(df2, aes(x = x, y = y, color = party_short)) +
  geom_parliament_seats() +
  theme_ggparliament() +
  labs(title = "Russia, 2016") +
  scale_colour_manual(values = df1$colour,
                      limits = df1$party_short)
ggplot(df3, aes(x = x, y = y, color = party_short)) +
  geom_parliament_seats() +
  theme_ggparliament() +
  labs(title = "Russia, 2016") +
  scale_colour_manual(values = df1$colour,
                      limits = df1$party_short)
ggplot(df4, aes(x = x, y = y, color = party_short)) +
  geom_parliament_seats() +
  theme_ggparliament() +
  labs(title = "Russia, 2016") +
  scale_colour_manual(values = df1$colour,
                      limits = df1$party_short)
