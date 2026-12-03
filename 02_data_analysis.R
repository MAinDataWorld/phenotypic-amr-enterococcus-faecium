
# ============================================================
# 1. Load packages and import cleaned data
# ============================================================

library(tidyverse)
library(AMR)

amr_data <- read_csv("data/cleaned/amr_analysis.csv")

# ============================================================
# 2. Prepare AMR interpretation variable
# ============================================================

# Convert susceptibility interpretations to the AMR package's
# specialised S/I/R data type

amr_data <- amr_data |>
  mutate(
    interpretation_amr = AMR::as.sir(interpretation)
  )

# Verify the AMR data type and interpretation categories
AMR::is.sir(amr_data$interpretation_amr)

amr_data |>
  count(interpretation_amr, sort = TRUE)


# ============================================================
# 3. Descriptive analysis
# ============================================================

# 3.1 Overall distribution of susceptibility interpretations

overall_summary <- amr_data |>
  group_by(interpretation_amr) |>
  summarise(
    count = n(),
    .groups = "drop"
  ) |>
  mutate(
    percentage = (count / sum(count)) * 100
  )


# 3.2 Resistance percentage by antibiotic

resistance_summary <- amr_data |>
  group_by(antibiotic) |>
  summarise(
    total_tests = sum(!is.na(interpretation_amr)),
    resistant = sum(interpretation_amr == "R"),
    resistance_percentage = AMR::resistance(
      interpretation_amr,
      minimum = 1
    ) * 100,
    .groups = "drop"
  ) |>
  arrange(desc(resistance_percentage))


# 3.3 S/I/R distribution by antibiotic

sir_summary <- amr_data |>
  group_by(antibiotic) |>
  summarise(
    total_R = sum(interpretation_amr == "R"),
    total_I = sum(interpretation_amr == "I"),
    total_S = sum(interpretation_amr == "S"),
    total_tests = total_R + total_I + total_S,
    percentage_R = AMR::proportion_R(
      interpretation_amr,
      minimum = 1
    ) * 100,
    percentage_I = AMR::proportion_I(
      interpretation_amr,
      minimum = 1
    ) * 100,
    percentage_S = AMR::proportion_S(
      interpretation_amr,
      minimum = 1
    ) * 100,
    .groups = "drop"
  ) |>
  arrange(antibiotic)


# ============================================================
# 4. Export summary tables
# ============================================================

write_csv(
  overall_summary,
  "output/tables/01_overall_summary.csv"
)

write_csv(
  resistance_summary,
  "output/tables/02_resistance_summary.csv"
)

write_csv(
  sir_summary,
  "output/tables/03_sir_summary.csv"
)


# ============================================================
# 5. Visualization
# ============================================================

# 5.1 Figure 1: Overall S/I/R distribution

overall_summary_plot <- overall_summary |>
  ggplot(
    aes(
      x = interpretation_amr,
      y = percentage,
      fill = interpretation_amr
    )
  ) +
  geom_col(width = 0.65) +
  AMR::scale_fill_sir() +
  labs(
    title = "Overall Distribution of Antimicrobial Susceptibility",
    x = "Interpretation",
    y = "Percentage of observations"
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold")
  )

ggsave(
  filename = "output/figures/01_overall_sir_distribution.png",
  plot = overall_summary_plot,
  width = 8,
  height = 5,
  dpi = 300
)


# 5.2 Figure 2: Resistance percentage by antibiotic

resistance_summary_plot <- resistance_summary |>
  ggplot(
    aes(
      x = reorder(antibiotic, resistance_percentage),
      y = resistance_percentage
    )
  ) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Observed Resistance Percentage by Antibiotic",
    x = "Antibiotic",
    y = "Resistance (%)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold")
  )

ggsave(
  filename = "output/figures/02_resistance_by_antibiotic.png",
  plot = resistance_summary_plot,
  width = 9,
  height = 7,
  dpi = 300
)


# 5.3 Figure 3: S/I/R distribution by antibiotic

# Reshape summary data into long format for plotting

sir_plot_data <- sir_summary |>
  mutate(
    antibiotic = reorder(antibiotic, percentage_R)
  ) |>
  select(
    antibiotic,
    percentage_R,
    percentage_I,
    percentage_S
  ) |>
  pivot_longer(
    cols = starts_with("percentage_"),
    names_to = "interpretation",
    values_to = "percentage"
  ) |>
  mutate(
    interpretation = str_remove(
      interpretation,
      "percentage_"
    ),
    interpretation = factor(
      interpretation,
      levels = c("S", "I", "R")
    )
  )

# Create stacked bar chart

sir_plot <- sir_plot_data |>
  ggplot(
    aes(
      x = antibiotic,
      y = percentage,
      fill = interpretation
    )
  ) +
  geom_col() +
  coord_flip() +
  AMR::scale_fill_sir() +
  labs(
    title = "Antimicrobial Susceptibility Distribution by Antibiotic",
    x = "Antibiotic",
    y = "Percentage",
    fill = "Interpretation"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold")
  )

ggsave(
  filename = "output/figures/03_sir_distribution_by_antibiotic.png",
  plot = sir_plot,
  width = 10,
  height = 8,
  dpi = 300
)


# 5.4 Figure 4: Susceptibility patterns across isolates

susceptibility_heatmap_plot <- amr_data |>
  ggplot(
    aes(
      x = antibiotic,
      y = isolate,
      fill = interpretation_amr
    )
  ) +
  geom_tile(color = "white") +
  AMR::scale_fill_sir() +
  labs(
    title = "Antimicrobial Susceptibility Patterns Across Isolates",
    x = "Antibiotic",
    y = "Isolate",
    fill = "Interpretation"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    ),
    plot.title = element_text(face = "bold")
  )

ggsave(
  filename = "output/figures/04_isolate_susceptibility_heatmap.png",
  plot = susceptibility_heatmap_plot,
  width = 12,
  height = 7,
  dpi = 300
)

