### Title: Testing GUSrelate
### Author: Alyssa Phillips
### Date: 3/13/2023

# library("devtools")
# devtools::install_github("tpbilton/GUSbase")
# devtools::install_github("tpbilton/GUSrelate")
library("GUSrelate")
library(vcfR)
library(stringr)
library(pheatmap)
library(egg)

# (1) Load data ----
file <- as.character("~/Tripsacum/pca:kinship/ALL.DP1_8.rename.100k.vcf")



# (2) Load in metadata ----
# ID, Ploidy, Group
vcf <- read.vcfR(file, verbose = FALSE )

# MAF filter
maf <- maf(vcf, element = 2)
hist(maf[,4])

vcf@gt <- vcf@gt[maf[,4] > 0.05,]
vcf@fix <- vcf@fix[maf[,4] > 0.05,]

# write.vcf(vcf, file = "~/Tripsacum/pca:kinship/ALL.DP1_8.maf05.100k.vcf")

# Create necessary input files
ID <- colnames(vcf@gt)[-1] %>% as.factor()
Ploidy <- rep(4, length(ID)) %>% as.factor()
Group <- str_split(ID, pattern = "_", simplify = T)[,1] %>% as.factor()

meta <- data.frame(ID, Ploidy, Group) # required column names
meta_file <- as.character("~/Tripsacum/pca:kinship/ALL.DP1_8.rename.100k.meta.csv")
# write.csv(meta, meta_file, 
#           row.names = F,
#           quote = F)

# (3) Creat GRM object ----
ra <- VCFtoRA("~/Tripsacum/pca:kinship/ALL.DP1_8.maf05.100k.vcf") # convert VCF to RA format
radata <- readRA(ra) # process RA file to RA object

grm <- makeGRM(RAobj = radata, 
               samfile = meta_file)

# (4) Compute genotype relatedness matrix (GRM) ----
seq_error = 0.01
grm$computeGRM(name = "GRM_VR", 
               method="VanRaden", 
               ep=seq_error)

# (5) PCA of GRM ----
grm$PCA(name = "GRM_VR", colour=NULL, shape=NULL) 

# (6) Plot GRM ----

grm_mat <- grm$extractGRM(name = "GRM_VR", IDvar=NULL)

## reload exported matrix
# grm_mat <- read.csv("~/Tripsacum/pca:kinship/VR_filt2024-08-26.csv",
                    # row.names = 1)
colnames(grm_mat) <- rownames(grm_mat)
grm_mat[1:5,1:5]

grm_num <- apply(grm_mat, 2, as.numeric)
diag(grm_num) <- NA
hist(grm_num, xlim = c(-0.5, 1))

pheatmap::pheatmap(grm_mat, main = "GUSrelate")

grm_mat_zeroed <- grm_mat
grm_mat_zeroed[grm_mat_zeroed < 0] <- 0
ph_plot <- pheatmap::pheatmap(grm_mat_zeroed)

ggsave(ph_plot, filename = "~/Tripsacum/manuscript_bits/Figures/grm_heatmap.jpeg", width = 7, height = 7, unit = "in")

tmp <- grm_mat_zeroed
tmp[tmp < 0.8] <- NA
View(tmp)



# Expected self-relatedness ~ 1-1.25
# Parent-offspring ~ 0.5-0.75
# Full-siblings ~ 0.5
# Unrelated = 0

# (7) Export GRM ----
grm$writeGRM(name = "GRM_VR", filename = paste0("~/Tripsacum/pca:kinship/VR_filt",Sys.Date(),".csv"), IDvar=NULL)

# (8) Compare to our estimation ----
## Load in hand-calculated matrix
hand_mat <- read.table("~/Tripsacum/pca:kinship/kinship.20k.42i.0.05MAF.txt")
colnames(hand_mat) <- rownames(hand_mat)
# hand_mat[hand_mat < 0] <- 0
pheatmap(hand_mat,
         main = "RILab") # plot

## Co-plot
colnames(hand_mat) == colnames(grm_mat)

plot(x = hand_mat[lower.tri(hand_mat)], 
     y = grm_mat[lower.tri(grm_mat)],
     xlab = "RILab",
     ylab = "GUSrelate",
     xlim = c(-0.5,0.5),
     ylim = c(-1,1),
     type = "n")
abline(coef = c(0,2)) # 1/0.5 = 2
abline(h=0, col = "light gray")
abline(v=0, col = "light gray")
points(hand_mat[lower.tri(hand_mat)], grm_mat[lower.tri(grm_mat)])

cor(hand_mat[lower.tri(hand_mat)], grm_mat[lower.tri(grm_mat)])

dev.off()
par(mfrow = c(1,2))
pheatmap(hand_mat,
         main = "RILab")
pheatmap(grm_mat, main = "GUSrelate")

