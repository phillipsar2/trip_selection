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
├─  environment.yml 
├─  scripts
│   ├── ebg                        <- genotyping
│   |   ├── ebg2glmatrix.R
│   |   ├── create.20k.ebg.af.sh
│   |   └── create.20k.ebg.af.R
│   ├── kinship <- genomic relatedness matrix
│   |   ├── 
│   |   └── GUSrelate.R
│   ├── repeat_abundance <- 
│   ├── snpcalling <- custom scripts for genotyping and variant filtering
│   └── modeling <- scripts for linear mixed models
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
├── qc <- quality check output for raw data
├── Snakefile
├── config.py
├── submit.json
└── submit.sh
</pre>


