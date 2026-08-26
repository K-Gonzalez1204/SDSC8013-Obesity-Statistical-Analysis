# STEP 2: EDA & Descriptive Statistics
source("scripts/00_setup.R")
clean_data <- readRDS("data/processed/obesity_clean.rds")

# Table 1: Baseline characteristics
sink("output/logs/02_baseline_summary.txt")
cat("=== Descriptive Statistics & Univariate Testing ===\n")
cat("\nKruskal-Wallis Test for Age across Obesity Levels:\n")
print(kruskal.test(Age ~ NObeyesdad, data = clean_data))

cat("\nFisher's Exact / Chi-Sq Test for Family History vs Obesity Levels:\n")
suppressWarnings(print(chisq.test(clean_data$family_history_with_overweight, clean_data$NObeyesdad)))

cat("\nKruskal-Wallis Test for Physical Activity (FAF) across Obesity Levels:\n")
print(kruskal.test(FAF ~ NObeyesdad, data = clean_data))
sink()

# Figures 
# Fig 1: Outcome distribution
p1 <- ggplot(clean_data, aes(x = NObeyesdad)) + geom_bar(fill="steelblue") + theme_minimal() + 
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(title = "Distribution of Obesity Levels")
ggsave("output/figures/fig1_outcome_distribution.png", p1, width = 8, height = 6)

# Fig 2: FAVC trend
p2 <- ggplot(clean_data, aes(x = NObeyesdad, fill = FAVC)) + 
  geom_bar(position = "fill") + theme_minimal() +
  scale_y_continuous(labels = scales::percent_format()) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(title = "Proportion of High Caloric Diets (FAVC) by Obesity Level", y="Percentage")
ggsave("output/figures/fig2_favc_trend.png", p2, width = 8, height = 6)

# Fig 3: FAF Boxplot
p3 <- ggplot(clean_data, aes(x = NObeyesdad, y = FAF, fill = NObeyesdad)) + 
  geom_boxplot(alpha=0.6, outlier.shape = NA) + geom_jitter(width=0.15, alpha=0.3) +
  theme_minimal() + guides(fill="none") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(title = "Physical Activity (FAF) Distribution across Obesity Levels", y="Frequency of Physical Activity")
ggsave("output/figures/fig3_faf_boxplot.png", p3, width = 8, height = 6)

print("Step 2 EDA completed.")
