# Phenotypic Antimicrobial Resistance Analysis of *Enterococcus faecium*

**A descriptive antimicrobial resistance (AMR) analysis using R to explore phenotypic susceptibility testing results from 19 *Enterococcus faecium* isolates across 18 antibiotics.**

The project demonstrates data cleaning, transformation, descriptive analysis, and visualisation using the Tidyverse and AMR packages.

## 1. Data Source and Scope

The data were obtained from the publicly available Zenodo dataset:

*A whole-genome sequencing dataset of nanopore raw signals for bacterial genotyping and methylation analysis – further information on AMR and BioProject.*

**Source:** [Zenodo – DOI: 10.5281/zenodo.17542640](https://doi.org/10.5281/zenodo.17542640)

The original workbook contains three worksheets:

- **Sheet 1:** *Enterococcus faecium* (EF)
- **Sheet 2:** *Klebsiella pneumoniae* (KP)
- **Sheet 3:** *Staphylococcus aureus* (SA)

This project exclusively analyses Sheet 1, containing the *Enterococcus faecium* results. Sheets 2 and 3 were not included.

According to the source description, susceptibility interpretations were based on MIC values and EUCAST 2023 guidelines, using species- and antibiotic-specific breakpoints.

The original interpretations were retained, with `*R` harmonised to `I` according to the source's stated interpretation.

## 2. Project Objectives

- Clean and restructure the original laboratory data.
- Harmonise susceptibility interpretations into S/I/R categories.
- Describe the overall distribution of susceptibility results.
- Calculate observed resistance percentages by antibiotic.
- Explore susceptibility patterns across individual isolates.
- Generate reproducible summary tables and visualisations.

## 3. Dataset Overview

| Characteristic | Description |
|---|---|
| Organism | *Enterococcus faecium* |
| Isolates | 19 |
| Antibiotics | 18 |
| Total observations | 342 |
| Data type | Phenotypic AMR testing |
| Main variables | Isolate, antibiotic, interpretation, MIC |

Each isolate had results for all 18 antibiotics, producing 342 observations.

Combination-related tests and the high-level gentamicin resistance screening test were excluded from the primary analysis.

## 4. Tools and R Packages

The project uses:

| Package | Application |
|---|---|
| **Tidyverse** | Data cleaning, transformation, summarisation, and visualisation |
| **readxl** | Importing Excel data |
| **janitor** | Standardising column names |
| **AMR** | S/I/R data conversion, resistance calculations, and susceptibility visualisation |

### Key R Functions

- `pivot_longer()` and `pivot_wider()` for data restructuring.
- `mutate()`, `filter()`, and `case_when()` for data preparation.
- `group_by()` and `summarise()` for descriptive analysis.
- `AMR::as.sir()` for S/I/R data conversion.
- `AMR::resistance()` and `AMR::proportion_R()`, `AMR::proportion_I()`, and `AMR::proportion_S()` for susceptibility calculations.
- `ggplot2` and `AMR::scale_fill_sir()` for visualisation.

## 5. Analysis Workflow

The project is organised into two R scripts.

### 01_data_cleaning.R

- Imports Sheet 1 from the original Excel workbook.
- Extracts isolate identifiers and measurement types from the original headers.
- Reshapes the data into a tidy format.
- Cleans antibiotic names and interpretation values.
- Excludes combination-related and screening tests.
- Harmonises the S/I/R interpretations.
- Validates and exports the cleaned dataset.

### 02_data_analysis.R

- Imports the cleaned dataset.
- Converts interpretations using the AMR package.
- Calculates overall susceptibility distributions.
- Summarises resistance percentages by antibiotic.
- Calculates antibiotic-specific S/I/R distributions.
- Exports summary tables and generates four figures.

## 6. Key Findings

### 6.1 Overall Susceptibility Distribution

Across 342 observations:

| Interpretation | Count | Percentage |
|---|---:|---:|
| Susceptible (S) | 109 | 31.87% |
| Intermediate (I) | 24 | 7.02% |
| Resistant (R) | 209 | 61.11% |
| **Total** | **342** | **100%** |

Resistance represented **61.11%** of all recorded observations.

### 6.2 Observed Resistance by Antibiotic

The highest observed resistance percentages were:

| Antibiotic | Resistant Isolates | Resistance |
|---|---:|---:|
| Ampicillin | 19/19 | 100% |
| Ampicillin/Sulbactam | 19/19 | 100% |
| Benzylpenicillin | 19/19 | 100% |
| Cefuroxim | 19/19 | 100% |
| Cefuroxim-Axetil | 19/19 | 100% |
| Imipenem | 19/19 | 100% |
| Levofloxacin | 19/19 | 100% |
| Moxifloxacin | 19/19 | 100% |
| Clindamycin | 18/19 | 94.74% |
| Erythromycin | 18/19 | 94.74% |
| Vancomycin | 15/19 | 78.95% |
| Teicoplanin | 5/19 | 26.32% |
| Tetracyclin | 1/19 | 5.26% |

No resistant interpretations were recorded for Linezolid, Nitrofurantoin, Quinupristin/Dalfopristin, Tigecycline, or Trimethoprim/Sulfamethoxazol.

However, Nitrofurantoin had four intermediate results, while all 19 Trimethoprim/Sulfamethoxazol results were intermediate.

### 6.3 Additional Susceptibility Patterns

- **Vancomycin:** 78.95% resistant.
- **Teicoplanin:** 73.68% susceptible.
- **Tetracyclin:** 94.74% susceptible.
- **Nitrofurantoin:** 78.95% susceptible and 21.05% intermediate.
- **Trimethoprim/Sulfamethoxazol:** 100% intermediate.
- **Linezolid, Tigecycline, and Quinupristin/Dalfopristin:** 100% susceptible.

These findings describe the analysed isolates only and should not be interpreted as comparative clinical effectiveness.

## 7. Visualisations

Four figures were generated using ggplot2 and the AMR package's S/I/R colour scale.

### Figure 1. Overall Distribution of Antimicrobial Susceptibility

![Overall S/I/R distribution](output/figures/01_overall_sir_distribution.png)

### Figure 2. Observed Resistance Percentage by Antibiotic

![Resistance by antibiotic](output/figures/02_resistance_by_antibiotic.png)

### Figure 3. Antimicrobial Susceptibility Distribution by Antibiotic

![S/I/R distribution by antibiotic](output/figures/03_sir_distribution_by_antibiotic.png)

### Figure 4. Antimicrobial Susceptibility Patterns Across Isolates

![Isolate susceptibility heatmap](output/figures/04_isolate_susceptibility_heatmap.png)

## 8. Project Structure and Outputs

```text
phenotypic-amr-enterococcus-faecium/
│
├── data/
│   ├── raw/
│   │   └── Phenotypic AMR testing.xlsx
│   │
│   └── cleaned/
│       └── amr_analysis.csv
│
├── output/
│   ├── tables/
│   │   ├── 01_overall_summary.csv
│   │   ├── 02_resistance_summary.csv
│   │   └── 03_sir_summary.csv
│   │
│   └── figures/
│       ├── 01_overall_sir_distribution.png
│       ├── 02_resistance_by_antibiotic.png
│       ├── 03_sir_distribution_by_antibiotic.png
│       └── 04_isolate_susceptibility_heatmap.png
│
├── 01_data_cleaning.R
├── 02_data_analysis.R
├── AMR_analysis.qmd
├── AMR_analysis.html
├── project.Rproj
└── README.md
```

## 9. Limitations

- **Small sample size:** Only 19 *E. faecium* isolates were analysed. Percentages are descriptive and should not be considered reliable population-level estimates.
- **Limited representativeness:** The dataset is not a representative national AMR surveillance sample, so findings cannot be generalised to the wider *E. faecium* population.
- **Source-based interpretations:** Original laboratory interpretations were retained rather than independently recalculated from MIC values.
- **Descriptive analysis:** The project does not establish causal relationships or population-level resistance patterns.
- **Clinical relevance:** Findings should not be used to make clinical treatment recommendations.
- **Isolate-level data:** If multiple isolates originated from the same patient, observations may not be statistically independent. Patient-level information was not incorporated.
- **Limited scope:** Only the *E. faecium* worksheet and 18 selected antibiotics were included.

## 10. Reproducibility

### Install the Required Packages

```r
install.packages(c("tidyverse", "readxl", "janitor", "AMR"))
```

### Run the Scripts in Order

1. `01_data_cleaning.R`
2. `02_data_analysis.R`

The scripts use relative file paths to organise the data, tables, and figures within the project directory.

The Quarto report can be rendered using:

```r
quarto::quarto_render("AMR_analysis.qmd")
```

The original Excel workbook should be placed in `data/raw/` before running the cleaning script.

---

**Technologies:** R · Tidyverse · AMR · readxl · janitor · ggplot2 · Quarto

**Skills Demonstrated:** Data Cleaning · Data Transformation · Descriptive Statistics · Antimicrobial Resistance Analysis · Data Visualisation · Reproducible Research
