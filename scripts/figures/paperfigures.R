### Tripsacum paper figures
### 12/18/2025

library(ggplot2)
library(dplyr)
library(viridis)
library(stringr)
library(forcats)

df_gs <- read.csv("~/Tripsacum/repeatAbundance/all.repeat.abundance.80cutoff.csv", 
               row.names = 1)
head(df_gs)
dim(df_gs)
str(df_gs)

df_traits <- read.csv("~/Tripsacum/trip_metadata.csv")
df_traits$Indiv <- paste0(df_traits$ecotype, "_", df_traits$individual)
head(df_traits)
dim(df_traits)

df <- merge(df_gs, df_traits, "Indiv", all = T)
df$Accession[is.na(df$Accession)] <- df$ecotype[!is.na(df$ecotype)]
df$GS.Mb[is.na(df$GS.Mb)] <- df$genome_size[!is.na(df$genome_size)]
df$Altitude[is.na(df$Altitude)] <- df$altitude[!is.na(df$altitude)]
df$Subspecies[is.na(df$Subspecies)] <- df$subspecies[!is.na(df$subspecies)]
df$Accession <- as.factor(df$Accession)
df$Altitude <- as.factor(df$Altitude)
dim(df)
str(df)

rpclass <- colnames(df)[8:21]

# Genome size boxplot
filter(df, GS.Mb < 7000) %>%
  summary()

5719 - 4735
1- 4735/5719

df_sub <- filter(df, GS.Mb < 7000)
dim(df_sub)

group_by(df_sub, Accession) %>% 
  summarise(GroupVariance=var(GS.Mb))
var(df_sub$GS.Mb)

# Genome size variation
# p_gs <- filter(df, GS.Mb < 7000) %>%
#   ggplot(aes(y = GS.Mb, x = "")) +
#     geom_boxplot() +
#     geom_point( aes(y = GS.Mb, color = Altitude, size = 0.05, alpha = 0.5), 
#                 position = position_jitter(width = 0.25)) +
#     theme_bw() +
#     ylab("Genome size (Mbp)") + xlab(NULL) +
#     theme(axis.ticks.x = element_blank(),
#           panel.grid = element_blank()) + 
#   scale_color_viridis(discrete = T) +
#   guides(size = "none", alpha = "none")

p_gs <- filter(df, GS.Mb < 7000) %>%
  ggplot(aes(y = GS.Mb, x = Subspecies)) +
  geom_boxplot() +
  geom_point( aes(y = GS.Mb, color = Altitude, alpha = 0.5), 
              position = position_jitter(width = 0.25),
              size = 3) +
  theme_bw() +
  ylab("Genome size (Mbp)") + xlab(NULL) +
  theme(axis.ticks.x = element_blank(),
        panel.grid = element_blank()) + 
  scale_color_viridis(discrete = T) +
  guides(size = "none", alpha = "none")

p_gs
ggsave(p_gs, filename = "~/Tripsacum/manuscript_bits/Figures/genomesize_subsp.pdf",
       height = 4, width = 3, unit = "in")

# p_gs <- filter(df, GS.Mb < 7000) %>%
#   ggplot(aes(y = GS.Mb, x = "")) +
#     geom_boxplot() +
#     geom_point( aes(y = GS.Mb, color = Altitude, size = 0.05, alpha = 0.5), 
#                 position = position_jitter(width = 0.25)) +
#     theme_bw() +
#     ylab("Genome size (Mbp)") + xlab(NULL) +
#     theme(axis.ticks.x = element_blank(),
#           panel.grid = element_blank()) + 
#   scale_color_viridis(discrete = T) +
#   guides(size = "none", alpha = "none")



# Proportion of repeat content
prop_df <- df[,c(rpclass)] / df$GS.Mb * 100
prop_df$Altitude <- df$Altitude
prop_df <- prop_df[complete.cases(prop_df),]

dim(prop_df)

mean(df_gs$allTE.abd/df_gs$GS.Mb)
mean(df_gs$X180knob.abd/df_gs$GS.Mb) *100
mean(df_gs$centromere.abd/df_gs$GS.Mb) *100

gs_long <- melt(setDT(prop_df), 
                id.vars = c("Altitude"),
                variable.name = "repeatclass")

gs_long$repeatclass = reorder(gs_long$repeatclass, gs_long$value, mean, decreasing = T)
my_labels <- c("all TEs", "LTR", "TIR", "Helitron", "180bp knob", "Centromere repeat", "Chloroplast", "Mitochondria", "TR1 knob", "Telomere repeat", "17S rRNA", "25S rRNA", "B repeat", "5.8S rRNA")
p_rp <- ggplot(gs_long, aes(y = value, x = repeatclass)) +
  geom_boxplot() +
  theme_bw() + 
  # facet_wrap(~repeatclass, scales = 'free') +
  ylab("Percent of sequenced bp") +
  xlab("Repeat class") +
  scale_x_discrete(labels = my_labels) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave(p_rp, filename = "~/Tripsacum/manuscript_bits/Figures/percent_of_repeatclass.pdf", height= 3, width = 7, unit = "in")

# Total repeat content
rowSums(prop_df[,1:14]) %>%
  summary()

# Genome size by altitude
p_gsbyalt <- ggplot(df_sub, 
                    aes(y = GS.Mb, 
                        x =fct_reorder(Accession, as.numeric(Altitude)), 
                        fill = Altitude)) +
              geom_boxplot() +
              theme_bw() + 
              ylab("Genome size (Mbp)") +
              xlab("Accession") +
              guides(fill = guide_legend("Altitude (m)")) +
              scale_fill_viridis(discrete = T)

p_gsbyalt
