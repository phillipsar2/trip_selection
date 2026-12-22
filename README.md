# Evaluating intraspecific genome size variance in Tripsacum dactyloides
Project managed by Julianna Porter and Alyssa Phillips

## Citation

## Project structure
This project is part Snakemake workflow (v4) and part bash scripting.

<pre>
├── README.md   
├── rules
|   ├── snp_calling.smk            <- read mapping and variant calling
|   ├── qualimap.smk               <- quality assessment of alignment
|   ├── genotypingpolyploids.smk   <- genotyping
|   └── bedtools.smk               <- calculate coverage of genomic elements
├─  scripts
│   ├── ebg                        <- genotyping
│   |   ├── ebg2glmatrix.R
│   |   ├── create.20k.ebg.af.sh
│   |   └── create.20k.ebg.af.R
│   ├── kinship           
│   |   ├── tdact_pca.R       <- filter 20k variants and run PCA
│   |   ├── GUSrelate.R       <- filter 100k variants and calculate genomic relatedness matrix
│   |   └── other             <- MAF and missing data filters
│   ├── repeat_abundance 
│   ├── snpcalling           <- custom scripts for genotyping and variant filtering
│   |   ├──  shufflevcf.sh   <- sample 100K snps
│   |   └── 
│   └── modeling             <- scripts for linear mixed models
│   |   └── linear.models.R 
│   └── figures
│   |   ├──  
│   |   └── 
├── data 
│   ├── 
│   |── 
│   |   ├──  
│   |   └── 
│   ├── 
│   ├── 
│   ├── 
│   ├── 
│   └── 
├── reports
├── qc                 <- quality check output for raw data
├── bamstomerge.tsv    <- files names per genotype to be merged
├── Snakefile
├── config.yaml
├─  environment0.yml 
├── submit.json
└── submit.sh
</pre>


