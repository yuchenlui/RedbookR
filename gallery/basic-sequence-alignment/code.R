
library(ggmsa)
library(ggplot2)
protein_sequences <- system.file("extdata", "sample.fasta",
                                 package = "ggmsa")
miRNA_sequences <- system.file("extdata", "seedSample.fa",
                               package = "ggmsa")
nt_sequences <- system.file("extdata", "LeaderRepeat_All.fa",
                            package = "ggmsa")

ggmsa(protein_sequences, 320, 350, color = "Clustal",
      font = "DroidSansMono", char_width = 0.5, seq_name = TRUE )
ggmsa(miRNA_sequences, color = "Chemistry_AA",
      font = "DroidSansMono", char_width = 0.5, seq_name = TRUE )
ggmsa(nt_sequences, color = "Chemistry_AA",
      font = "DroidSansMono", char_width = 0.5, seq_name = TRUE )

available_colors()
ggmsa(protein_sequences, start = 320, end = 360, color = "Clustal", show.legend = TRUE)
ggmsa(protein_sequences, start = 330, end = 360, color = "Chemistry_AA", show.legend = TRUE)
ggmsa(protein_sequences, start = 330, end = 360, color = "Shapely_AA", show.legend = TRUE)
ggmsa(protein_sequences, start = 330, end = 360, color = "Taylor_AA", show.legend = TRUE)
ggmsa(protein_sequences, start = 330, end = 360, color = "Zappo_AA", show.legend = TRUE)
ggmsa(protein_sequences, start = 330, end = 360, color = "LETTER", show.legend = TRUE)

library(RColorBrewer)
library(pals)
my_pal <- colorRampPalette(rev(brewer.pal(n = 9, name = "Reds")))
my_cutstom <- data.frame(names = c(LETTERS[1:26],"-"),
                         color = my_pal(27),
                         stringsAsFactors = FALSE)
head(my_cutstom)
pals::pal.bands(my_cutstom$color)
ggmsa(protein_sequences, 300, 345,
      custom_color = my_cutstom,
      char_width = 0.5,
      border = "white",
      show.legend = TRUE)

available_fonts()
ggmsa(protein_sequences, start = 340, end = 360, font = "helvetical")
ggmsa(protein_sequences, start = 340, end = 360, font = "TimesNewRoman")
ggmsa(protein_sequences, start = 340, end = 360, font = "DroidSansMono")
ggmsa(protein_sequences, start = 340, end = 360, font = NULL)

ggmsa(protein_sequences, 320, 350, char_width = 0.5, seq_name = TRUE) +
  geom_seqlogo(color = "Chemistry_AA")

ggmsa(nt_sequences, font = NULL,color = "Chemistry_NT") +
  geom_seqlogo(color = "Chemistry_NT") + geom_GC() +
  theme(legend.position = "none")

ggmsa(miRNA_sequences, char_width = 0.5, color = "Chemistry_NT") +
  geom_seed(seed = "GAGGUAG", star = TRUE)
ggmsa(miRNA_sequences, char_width = 0.5, seq_name = TRUE, none_bg = TRUE) +
  geom_seed(seed = "GAGGUAG")

ggmsa(protein_sequences, 320, 350, char_width = 0.5, seq_name = TRUE) +
  geom_msaBar()

RF03120 <- system.file("extdata/Rfam/RF03120_SS.txt", package="ggmsa")
RF03120_fas <- system.file("extdata/Rfam/RF03120.fasta", package="ggmsa")
SS <- readSSfile(RF03120, type = "Vienna")
ggmsa(RF03120_fas, font = NULL,border = NA, color = "Chemistry_NT", seq_name = FALSE) +
  geom_helix(SS)

ggmsa(protein_sequences, start = 320, end = 360, char_width = 0.5)

ggmsa(protein_sequences, start = 320, end = 360, none_bg = TRUE) +
  theme_void()

ggmsa(protein_sequences, 164, 213, seq_name = TRUE)

ggmsa(protein_sequences, 190, 213, font = NULL, show.legend = TRUE)

ggmsa(protein_sequences, 164, 213, font = NULL, border = NA)
ggmsa(protein_sequences, 164, 213, font = NULL, border = "white")

ggmsa(protein_sequences, 164, 213, position_highlight = c(190, 195), char_width = 0.5)

seqlogo(protein_sequences, start = 330, end = 350, color = "Chemistry_AA", font = "DroidSansMono")
seqlogo(nt_sequences, start = 1, end = 20, color = "Chemistry_NT", font = "DroidSansMono")

negative <-  system.file("extdata", "Gram-negative_AKL.fasta", package = "ggmsa")
positive <-  system.file("extdata", "Gram-positive_AKL.fasta", package = "ggmsa")
ggSeqBundle(negative, bundle_color = "red")
ggSeqBundle(msa = c(negative,positive))

transat_file <- system.file("extdata", "helix.txt", package = "R4RNA")
known_file <- system.file("extdata", "vienna.txt", package = "R4RNA")
connect_file <- system.file("extdata", "connect.txt", package = "R4RNA")
known <- readSSfile(known_file, type = "Vienna")
transat <- readSSfile(transat_file, type = "Helix")
connect <- readSSfile(connect_file , type = "Connect")
gghelix(known)
gghelix(list(known = known, predicted = transat), overlap = FALSE)
gghelix(list(known = known, predicted = transat), color_by = "value", overlap = TRUE)
gghelix(list(known = known, predicted = connect), overlap = TRUE)

ggmsa(protein_sequences, 330, 350, char_width = 0.5,
      seq_name = T, consensus_views = T,
      disagreement = T, use_dot = T)
ggmsa(protein_sequences, 330, 350, char_width = 0.5,
      seq_name = T, consensus_views = T,
      disagreement = F, use_dot = F)
ggmsa(protein_sequences, 330, 350, char_width = 0.5,
      seq_name = T, consensus_views = T,
      disagreement = F, use_dot = F,
      ignore_gaps = T)
ggmsa(protein_sequences, 330, 350, char_width = 0.5,
      seq_name = T, consensus_views = T ,
      use_dot = T, ref = "PH4H_Rhizobium_loti")

ggmsa(protein_sequences, 320, 350, color = "Chemistry_AA",
      seq_name = T ,border = "white", by_conservation = TRUE)

library(Biostrings)
fa <- readAAStringSet('sample.fasta')
ggmsa(fa,
      start = 330, end = 360,
      font = "TimesNewRoman",
      color = "Chemistry_AA",
      char_width = 0.6,
      border = "white",
      show.legend = F
      )+
  geom_seqlogo(color = "Chemistry_AA",
               font = "TimesNewRoman",
               adaptive = F)+
  geom_msaBar()
