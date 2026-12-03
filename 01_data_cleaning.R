
# ============================================================
# 1. Load packages
# ============================================================

library(tidyverse)
library(readxl)
library(janitor)


# ============================================================
# 2. Import raw AMR data
# ============================================================

# Import the Enterococcus faecium worksheet
data_EF <- read_excel(
  "data/raw/Phenotypic AMR testing.xlsx",
  sheet = 1,
  skip = 1,
  col_names = FALSE
)


# ============================================================
# 3. Prepare column names and remove header rows
# ============================================================

# Extract isolate identifiers and measurement types
isolate_names <- as.character(unlist(data_EF[1, -1]))
measurement_names <- as.character(unlist(data_EF[2, -1]))

# Combine the two header rows
new_names <- paste(isolate_names, measurement_names, sep = "_")

# Assign column names and remove the original header rows
names(data_EF) <- c("Antibiotic", new_names)

data_EF <- data_EF[-c(1, 2), ]

# Reset row names
rownames(data_EF) <- NULL

# Standardise column names
data_EF <- data_EF |>
  clean_names()


# ============================================================
# 4. Reshape data into long format
# ============================================================

data_EF <- data_EF |>
  pivot_longer(
    cols = -antibiotic,
    names_to = c("isolate", "measure"),
    names_pattern = "^(ef\\d+)_(interpret|mic)$",
    values_to = "result"
  ) |>
  pivot_wider(
    names_from = measure,
    values_from = result
  ) |>
  mutate(
    antibiotic = str_trim(antibiotic),
    isolate = str_to_upper(isolate),
    interpret = str_trim(as.character(interpret)),
    mic = str_trim(as.character(mic))
  )


# ============================================================
# 5. Inspect the reshaped dataset
# ============================================================

glimpse(data_EF)

# Review interpretation categories and their frequencies
data_EF |>
  count(interpret, sort = TRUE)

# Review antibiotic names
data_EF |>
  distinct(antibiotic) |>
  arrange(antibiotic)

# Identify special screening and combination-related tests
data_EF |>
  filter(
    str_starts(antibiotic, "\\+") |
      str_detect(str_to_lower(antibiotic), "gentamicin")
  )


# ============================================================
# 6. Create the primary analysis dataset
# ============================================================

data_primary <- data_EF |>
  filter(
    !str_starts(antibiotic, "\\+"),
    !str_detect(
      str_to_lower(antibiotic),
      "gentamicin"
    )
  ) |>
  mutate(
    interpretation = case_when(
      interpret == "*R" ~ "I",
      interpret %in% c("S", "I", "R") ~ interpret,
      TRUE ~ NA_character_
    )
  )


# ============================================================
# 7. Validate the cleaned dataset
# ============================================================

# Dataset dimensions
dim(data_primary)

# Number of unique isolates and antibiotics
n_distinct(data_primary$isolate)
n_distinct(data_primary$antibiotic)

# Missing values
colSums(is.na(data_primary))

# Distribution of harmonised interpretations
data_primary |>
  count(interpretation, sort = TRUE)

# Confirm the antibiotics included in the analysis
data_primary |>
  distinct(antibiotic) |>
  arrange(antibiotic)

# ============================================================
# 8. Export the cleaned dataset
# ============================================================

dir.create(
  "data/cleaned",
  showWarnings = FALSE
)

write_csv(
  data_primary,
  "data/cleaned/amr_analysis.csv"
)

