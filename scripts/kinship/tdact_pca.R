### Title: T. dact PCA
### Author: Alyssa Phillips
### Date: 9/29/22

library(dplyr)
library(ggplot2)
library(viridis)

# Load data ----
af <- read.csv("~/Tripsacum/pca:kinship/20k.42i.0.05MAF.alt.af.txt", sep = "\t")

str(af)
af[1:3,1:3]
dim(af)

meta <- read.csv("~/Tripsacum/pca:kinship/metadata.txt", sep = "\t")
head(meta)
str(meta)

meta$ecotype <- as.factor(meta$ecotype)
meta$pop <- as.factor(meta$pop)
meta$subspecies <- as.factor(meta$subspecies)

meta2 <- read.csv("~/Downloads/Table S1 - Population and Genotype metadata - Population metadata.csv")
head(meta2)
meta2$Accession <- as.factor(meta2$Accession)

meta_comb <- merge(x = meta, y = meta2, by.x = 'pop', by.y = 'Accession')

## exclude 2 clones of 3 ----
clones <- c("25618_6", "25618_9", "25618_10")
drop <- sample(clones, 2)

af <- af[,!colnames(af) %in% paste0("X", drop)]
meta_comb <- meta_comb[!meta_comb$ecotype %in% drop,]

# Global centering ----
# g_c <- apply(g_t,2,function(d) (d-mean(d))) # center by mean allele freq of SNP

# sum(is.na(g_c))
# g_c[is.na(g_c)] <- 0

# Assess maf 
mean_af <- rowMeans(af, na.rm = T)## Average for each SNP 
length(mean_af)

keep_sites <- mean_af[mean_af > 0.05 & mean_af < 0.95] # maf filter
af_sub <- af[rownames(af) %in% names(keep_sites),]
dim(af_sub)

# Assess missing data ----
missing_sites <- colSums(is.na(af_sub))

# Repace missing data with mean genotype of each site
k <- which(is.na(af_sub), arr.ind=TRUE)
af_sub[k] <- rowMeans(af_sub, na.rm=TRUE)[k[,1]]

### run pca
pca_out <- prcomp(t(af_sub), scale. = F, center = F)
dim(pca_out$x)
pve <- summary(pca_out)$importance[2,1:5]
pve

# pca_df <- data.frame(Pop=as.character(pop_list),
# Ploidy=as.character(pl_list),
# pca_out$x[,1:5])
pca_df <- data.frame(pca_out$x[,1:5])
tmp <- pca_df[order(row.names(pca_df)), ]
tmp$ecotype <- gsub('X', '', rownames(tmp))
# mtmp <- meta[order(meta$ecotype), ]


# df <- data.frame(tmp, pop = mtmp$pop, subsp = mtmp$subspecies, alt = mtmp$altitude)
df <- merge(tmp, meta_comb, by = 'ecotype')

df$subsp <- as.factor(df$subsp)
df$pop <- as.factor(df$pop)
df$alt <- as.factor(df$alt)
# df$miss <- missing_sites

## ind accidentally swapped here: 
# df[10,6:8] <- c("25612","mexicanum","1250") # X25560_3
# df[15,6:8] <- c("25560","hispidum","160") # X25612_3

df <- df %>% 
  dplyr::select(ecotype, PC1, PC2, PC3, 
                pop, altitude, subspecies, 
                Latitude, Longitude, 
                Date.collected) %>% 
  unique()
df[df$ecotype == '25560_3',c(5,7,6)] <- c("25612","mexicanum","1250")
df[df$ecotype == '25612_3',c(5,7,6)] <- c("25560","hispidum","160")


### Plot ---- 
xlab <- paste("PC1 (",round(pve[1]*100,2),"%)",sep="")
ylab <- paste("PC2 (",round(pve[2]*100,2),"%)",sep="")
pca_plot <- ggplot(data = df, aes(x=PC1, y=PC2, color = altitude, shape = subspecies)) + 
  geom_point(size = 4) +
  xlab(xlab) + ylab(ylab) +
  guides(fill = guide_legend(override.aes=list(pch=21)),
         color = guide_legend(title = "Altitude"),
         shape = guide_legend(title = "Variety")) +
  theme_bw() +
  scale_color_viridis(discrete = T)

pca_plot

cor(df$PC2, as.numeric(df$Latitude))


ggsave(pca_plot, filename = "~/Tripsacum/manuscript_bits/Figures/PCA_by_ssp_alt_noclones.pdf",
       width = 5, height = 4, unit = "in")

xlab <- paste("PC1 (",round(pve[1]*100,2),"%)",sep="")
ylab <- paste("PC3 (",round(pve[3]*100,2),"%)",sep="")
pca_plot <- ggplot(data = df, aes(x=PC1, y=PC3, color = alt, shape = subsp)) + 
  geom_point(size = 4) +
  xlab(xlab) + ylab(ylab) +
  guides(fill = guide_legend(override.aes=list(pch=21)),
         color = guide_legend(title = "Altitude"),
         shape = guide_legend(title = "Subspecies")) +
  theme_bw() +
  scale_color_viridis(discrete = T)

pca_plot

ggsave(pca_plot, filename = "~/Tripsacum/manuscript_bits/Figures/PCA_by_ssp_alt.pdf",
       width = 5, height = 4, unit = "in")

xlab <- paste("PC2 (",round(pve[2]*100,2),"%)",sep="")
ylab <- paste("PC3 (",round(pve[3]*100,2),"%)",sep="")
ggplot(data = df, aes(x=PC2, y=PC3, color = alt, shape = subsp)) + 
  geom_point(size = 4) +
  xlab(xlab) + ylab(ylab) +
  guides(fill = guide_legend(override.aes=list(pch=21)),
         color = guide_legend(title = "Altitude"),
         shape = guide_legend(title = "Subspecies")) +
  theme_bw() +
  scale_color_viridis(discrete = T)



## missing data doesn't explain patterns
xlab <- paste("PC1 (",round(pve[1]*100,2),"%)",sep="")
ylab <- paste("PC2 (",round(pve[2]*100,2),"%)",sep="")
ggplot(data = df, aes(x=PC1, y=PC2, size = miss)) + 
  geom_point() +
  xlab(xlab) + ylab(ylab) +
  guides() +
  theme_bw()

## lat lon?

ggplot(data = df, aes(x=PC1, y=PC3, color = as.numeric(altitude), shape = subspecies)) + 
  geom_point(size = 4) +
  theme_bw() 

ggplot(data = df, aes(x=Longitude, y=Latitude, color = PC1, shape = pop)) + 
  geom_point(size = 4, alpha = 0.2) +
  # xlab(xlab) + ylab(ylab) +
  # guides(fill = guide_legend(override.aes=list(pch=21)),
  #        color = guide_legend(title = "Altitude"),
  #        shape = guide_legend(title = "Subspecies")) +
  theme_bw() +
  scale_color_viridis(discrete = F)
