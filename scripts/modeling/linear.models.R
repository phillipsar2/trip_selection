# Linear Mixed Effect Models ----
## Written By: Julianna Porter

## 1. load required packages ----
library(remotes)
library(devtools)
# devtools::install_github("variani/lme4qtl")
library(lme4qtl)
library(lme4)
library(dplyr)

## 2. load data & format ----
mydata <- read.csv("~/Tripsacum/modeling data/01262026/all.repeat.abundance.80cutoff.csv")
# making sure variables are treated correctly 
str(mydata)

mydata$fAccession <- as.factor(mydata$Accession)
mydata$fIndiv <- as.factor(mydata$Indiv)
mydata$Altitude <- as.numeric(mydata$Altitude)
mydata$Subspecies <- as.factor(mydata$Subspecies)

# create numeric ID for each genotype --> make consistent btwn kinship and data
mydata$ID <- seq(from = 1, to = length(mydata$fIndiv), by = 1)
mydata$fID <- as.factor(mydata$ID)
str(mydata)

# load kinship matrix
kinship42 <- read.csv("~/Tripsacum/modeling data/01262026/VR_filt2024-08-26.csv", header = T, row.names = 1)
colnames(kinship42) <- gsub("X", "", colnames(kinship42)) # R puts "X" infront of every column that begins with a number, this line removes that so they match indiv IDs in mydata

# subset kinship matrix to include 24 individuals with GS data:
kinship <- kinship42[mydata$Indiv %in% row.names(kinship42), mydata$Indiv %in% colnames(kinship42)]

kinship <- kinship42[rownames(kinship42) %in% mydata$Indiv, colnames(kinship42) %in% mydata$Indiv]
dim(kinship)

# order data to match kinship
mydata <- mydata[match(rownames(kinship), mydata$Indiv),]
mydata <- mydata[complete.cases(mydata),]
dim(mydata)

# set kinship row and col names to be numeric ID
rownames(kinship) <- mydata$ID
colnames(kinship) <- mydata$ID
str(kinship)

# Multiply by identity matrix
scaler = 0.1
identity <- matrix(0, 24, 24)
diag(identity) <- 2:25
kin_fix <- kinship+scaler*identity

# convert kinship to a sparse matrix 
kin_fix <- as(as.matrix(kin_fix), 'sparseMatrix')
# kin <- as(as.matrix(kinship), 'sparseMatrix')

# pheatmap::pheatmap(kin)
pheatmap::pheatmap(kin_fix)

# make sure IDs match 
#coord$id <- replace(coord$id, "_", "") # ERROR: don't know what coord is or where it came form
all(mydata$fID %in% colnames(kin))

## 3. build model 1 (GS ~ Alt) ----
## lmer4qtl
library(emmeans)
library(multcomp)
# What is the effect of Altitude on genome size at each level of subspecies?
model1 <- relmatLmer(GS.Mb ~ Subspecies + Altitude:Subspecies + (1|fID),
                     data = mydata,
                     relmat = list(fID = kin_fix))
summary(model1)

car::Anova(model1, type = "3")
mod1_means <- emmeans(model1, specs = 'Subspecies',by='Altitude',lmer.df = 'K') # specific effects
subspecies_effects = contrast(mod1_means,
                           method = "pairwise")
print(summary(subspecies_effects,infer = c(T,T), level = 1-0.05/2))
# cld(mod1_means,level = 0.05/2)

## 4. build model 2 (Repeat ~ Alt) ----
# class <- colnames(mydata)[grep("abd", colnames(mydata))]
# 
# i = class[1]
# for( i in class){
#   mod <- relmatLmer(formula(paste0(i," ~ Altitude + GS.Mb + (1|fAccession) +(1|fID)")),
#                     mydata,
#                     relmat = list(fID = kin_fix))
#   mod_df <- car::Anova(mod, type = "3") %>% as.data.frame()
#   tmp <- summary(mod)
#   tmp$coefficients
# }

### all repeats ----
mydata$allrepeats.abd <- rowSums(mydata[,c(9:17, 20:22)])
allrepeats <- relmatLmer(allrepeats.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fAccession) +(1|fID),
                    mydata,
                    relmat = list(fID = kin_fix))
car::Anova(allrepeats, type = "3")
summary(allrepeats)

allrepeats <- relmatLmer(allrepeats.abd ~ GS.Mb + (1|fAccession) +(1|fID),
                         mydata,
                         relmat = list(fID = kin_fix))
car::Anova(allrepeats, type = "3")
summary(allrepeats)


### allTE ----
allTE <- relmatLmer(allTE.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fAccession) +(1|fID),
                  mydata,
                  relmat = list(fID = kin_fix))
car::Anova(allTE, type = "3")
summary(allTE)


### LTR ----
LTR <- relmatLmer(LTR.abd ~ GS.Mb + Subspecies + Altitude:Subspecies  + (1|fAccession) +(1|fID),
                         mydata,
                         relmat = list(fID = kin_fix))
car::Anova(LTR, type = "3")
summary(LTR)

### TIR ----
TIR <- relmatLmer(TIR.abd ~  GS.Mb + Subspecies + Altitude:Subspecies + (1|fAccession) + (1|fID),
                  mydata,
                  relmat = list(fID = kin_fix))
car::Anova(TIR, type = "3")
summary(TIR)

### helitron ----
helitron <- relmatLmer(helitron.abd ~  GS.Mb + Subspecies + Altitude:Subspecies + (1|fAccession) + (1|fID),
                       mydata,
                       relmat = list(fID = kin_fix))
car::Anova(helitron, type = "3")
summary(helitron)

### 180knob ----
knob180 <- relmatLmer(X180knob.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fAccession) + (1|fID),
                         mydata,
                         relmat = list(fID = kin_fix))
car::Anova(knob180, type = "3")

### centromere ----
centromere <- relmatLmer(centromere.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fAccession) + (1|fID),
                     mydata,
                     relmat = list(fID = kin_fix)) 
car::Anova(centromere, type = "3")

### telomere ----
telomere <- relmatLmer(telomere.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fAccession) +  (1|fID),
                       mydata,
                       relmat = list(fID = kin_fix))
car::Anova(telomere, type = "3")


### maizeTR1 ----
maizeTR1 <- relmatLmer(maizeTR1.abd ~  GS.Mb + Subspecies + Altitude:Subspecies +  (1|fID),
                       mydata,
                       relmat = list(fID = kin_fix))
car::Anova(maizeTR1, type = "3")

### brepeat ----
brepeat <- relmatLmer(brepeat.abd ~  GS.Mb + Subspecies + Altitude:Subspecies+  (1|fID),
                      mydata,
                      relmat = list(fID = kin_fix))
car::Anova(brepeat, type = "3")

### 17SrRNA ----
rRNA17S <- relmatLmer(X17SrRNA.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fID),
                      mydata,
                      relmat = list(fID = kin_fix))
car::Anova(rRNA17S, type = "3")

### 25SrRNA ----
rRNA25S <- relmatLmer(X25SrRNA.abd ~  GS.Mb + Subspecies + Altitude:Subspecies + (1|fID),
                      mydata,
                      relmat = list(fID = kin_fix))
car::Anova(rRNA25S, type = "3")

### 5.8SrRNA ----
rRNA5.8S <- relmatLmer(X5.8SrRNA.abd ~ GS.Mb + Subspecies+ Altitude:Subspecies + (1|fID),
                      mydata,
                      relmat = list(fID = kin_fix))
car::Anova(rRNA5.8S, type = "3")

### mitochondria ----
mitochondria <- relmatLmer(mitochondria.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fID),
                           mydata,
                           relmat = list(fID = kin_fix))
car::Anova(mitochondria, type = "3")

### chloroplast ----
chloroplast <- relmatLmer(chloroplast.abd ~ GS.Mb + Subspecies + Altitude:Subspecies + (1|fID),
                          mydata,
                          relmat = list(fID = kin_fix))
car::Anova(chloroplast, type = "3")

# Alpha at 95% Confidence level ----
alpha = 0.05/14 # bonferroni test correction 
alpha

# Figures ----
library(sjPlot)
# plot(mydata$GS.Mb, mydata$allTE.abd )
sjPlot::set_theme(
  axis.title.size = 1,
  axis.textsize = 1,
  axis.title.color = "black",
  axis.textcolor = "black",
  base = theme_sjplot(),
  axis.linecolor = "black" 
  
)

## Model 1 ----
plot_model(model1, type = "pred", terms = c("Altitude", "Subspecies"),
           show.data = T, 
           title = "", 
           # colors = "black",
           axis.title = c("Altitude (m)", "Genome size (Mbp)"))



# library(ggplot2)
# ggplot(mydata, aes(x = Altitude, y = GS.Mb, shape = Subspecies)) +
#   geom_point(size = 3) +
#   theme(legend.position = "none") +
#   xlab("Altitude (m)") +
#   ylab("Genome size (Mbp)")

ggsave("~/Tripsacum/manuscript_bits/Figures/model1_interaction.pdf",
       height = 3, width = 4.5, units = "in")
ggsave("~/Tripsacum/manuscript_bits/Figures/model1_interaction.jpg",
       height = 3, width = 4.5, units = "in")


## Model 2 ----
p_allTE <- plot_model(allTE, type = "pred", terms = c("GS.Mb"),
           show.data = T, 
           title = "",
           colors = "black",
           ci.lvl = 0.95,
           axis.title = c("Genome size (Mbp)", "Total TE abundance (Mbp)"))

p_LTR <- plot_model(LTR, type = "pred", terms = c("GS.Mb"),
                      show.data = T, 
                      title = "",
                      colors = "black",
                      ci.lvl = 0.95,
                      axis.title = c("Genome size (Mbp)", "LTR retrotransposon abundance (Mbp)"))

p_TIR <- plot_model(TIR, type = "pred", terms = c("GS.Mb"),
                      show.data = T, 
                      title = "",
                      colors = "black",
                      ci.lvl = 0.95,
                      axis.title = c("Genome size (Mbp)", "DNA transposon abundance (Mbp)"))

p_heli <- plot_model(helitron, type = "pred", terms = c("GS.Mb"),
                      show.data = T, 
                      title = "",
                      colors = "black",
                      ci.lvl = 0.95,
                      axis.title = c("Genome size (Mbp)", "Helitron abundance (Mbp)"))

p_knob180 <- plot_model(knob180, type = "pred", terms = c("GS.Mb"),
           show.data = T, 
           title = "",
           colors = "black",
           ci.lvl = 0.95,
           axis.title = c("Genome size (Mbp)", "180 bp knob abundance (Mbp)"))

p_TR1 <- plot_model(maizeTR1, type = "pred", terms = c("GS.Mb"),
           show.data = T, 
           title = "",
           colors = "black",
           ci.lvl = 0.95,
           axis.title = c("Genome size (Mbp)", "TR1 abundance (Mbp)"))

p_mito <- plot_model(mitochondria, type = "pred", terms = c("GS.Mb"),
                    show.data = T, 
                    title = "",
                    colors = "black",
                    ci.lvl = 0.95,
                    axis.title = c("Genome size (Mbp)", "Mitochondria abundance (Mbp)"))

p_chloro <- plot_model(chloroplast, type = "pred", terms = c("GS.Mb"),
                     show.data = T, 
                     title = "",
                     colors = "black",
                     ci.lvl = 0.95,
                     axis.title = c("Genome size (Mbp)", "Chloroplast abundance (Mbp)"))

p_rRNA17S <- plot_model(rRNA17S, type = "pred", terms = c("GS.Mb"),
                       show.data = T, 
                       title = "",
                       colors = "black",
                       ci.lvl = 0.95,
                       axis.title = c("Genome size (Mbp)", "17S rRNA abundance (Mbp)"))

p_rRNA25S <- plot_model(rRNA25S, type = "pred", terms = c("GS.Mb"),
                        show.data = T, 
                        title = "",
                        colors = "black",
                        ci.lvl = 0.95,
                        axis.title = c("Genome size (Mbp)", "25S rRNA abundance  (Mbp)"))

p_rRNA5.8S <- plot_model(rRNA5.8S, type = "pred", terms = c("GS.Mb"),
                        show.data = T, 
                        title = "",
                        colors = "black",
                        ci.lvl = 0.95,
                        axis.title = c("Genome size (Mbp)", "5.8S rRNA abundance (Mbp)"))


p_cent <- plot_model(centromere, type = "pred", terms = c("GS.Mb"),
                         show.data = T, 
                         title = "",
                         colors = "black",
                         ci.lvl = 0.95,
                         axis.title = c("Genome size (Mbp)", "Centromere repeat abundance (Mbp)"))

p_telo <- plot_model(telomere, type = "pred", terms = c("GS.Mb"),
                     show.data = T, 
                     title = "",
                     colors = "black",
                     ci.lvl = 0.95,
                     axis.title = c("Genome size (Mbp)", "Telomere repeat abundance (Mbp)"))

p_brep <- plot_model(brepeat, type = "pred", terms = c("GS.Mb"),
                     show.data = T, 
                     title = "",
                     colors = "black",
                     ci.lvl = 0.95,
                     axis.title = c("Genome size (Mbp)", "B repeat abundance (Mbp)"))

# library(ggpubr)
ggarrange(p_allTE, p_LTR, p_TIR, p_heli, p_knob180, p_chloro, p_mito, p_TR1, p_cent, p_telo, p_brep, p_rRNA17S, p_rRNA25S, p_rRNA5.8S, 
          ncol = 4, nrow = 4, labels = "AUTO"
          )
ggsave("~/Tripsacum/manuscript_bits/Figures/abundance_by_gs_panel.pdf",
       height = 7, width = 9, units = "in")
ggsave("~/Tripsacum/manuscript_bits/Figures/abundance_by_gs_panel.jpg",
       height = 7, width = 9, units = "in")
