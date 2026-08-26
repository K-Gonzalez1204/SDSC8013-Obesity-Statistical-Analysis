# STEP 5: Advanced Visualization
source("scripts/00_setup.R")
clean_data <- readRDS("data/processed/obesity_clean.rds")
model_main <- readRDS("data/processed/model_main.rds")

# Marginal effects generation
# Fix other variables at baseline/mean for estimated category probabilities
new_data <- expand.grid(
  FAVC = c("yes", "no"),
  Gender = c("Female", "Male"),
  Age = mean(clean_data$Age),
  FCVC = mean(clean_data$FCVC, na.rm=T),
  FAF = mean(clean_data$FAF, na.rm=T),
  TUE = mean(clean_data$TUE, na.rm=T),
  family_history_with_overweight = "no",
  SMOKE = "no",
  CALC = "no",
  SCC = "no",
  NCP = mean(clean_data$NCP, na.rm=T),
  CH2O = mean(clean_data$CH2O, na.rm=T),
  CAEC = factor("Sometimes", levels=levels(clean_data$CAEC)),
  MTRANS = factor("Public_Transportation", levels=levels(clean_data$MTRANS))
)

# Estimate marginal probabilities from the primary ordinal model
preds <- predict(model_main, newdata = new_data, type = "probs")
pred_df <- cbind(new_data, preds) %>%
  pivot_longer(cols = Insufficient_Weight:Obesity_Type_III, 
               names_to = "Obesity_Level", values_to = "Probability") %>%
  mutate(Obesity_Level = factor(Obesity_Level, levels = levels(clean_data$NObeyesdad)))

# Fig 5: Marginal Probabilities Plot
p_marg <- ggplot(pred_df, aes(x = Obesity_Level, y = Probability, fill = FAVC)) +
  geom_col(position = "dodge") +
  facet_wrap(~Gender) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(
    title = "Expected Probabilities by FAVC and Gender",
    subtitle = "Adjusted for other variables set to baseline/mean",
    x = "Obesity Level", y = "Probability"
  )

ggsave("output/figures/fig5_marginal_effects.png", p_marg, width = 8, height = 6)

### Forest Plot of Adjusted Odds Ratios
res_tidy <- tidy(model_main, conf.int = TRUE, exponentiate = TRUE) %>%
  filter(coef.type == "coefficient") %>%
  filter(term %in% c("Age", "GenderMale", "FAVCyes", "FAF", "FCVC", "family_history_with_overweightyes"))

p_forest <- ggplot(res_tidy, aes(y = reorder(term, estimate), x = estimate, xmin = conf.low, xmax = conf.high)) +
  geom_point(color = "darkred", size = 3) +
  geom_errorbar(width = 0.2, color = "darkred") +
  geom_vline(xintercept = 1, linetype = "dashed", color = "blue", linewidth = 1) +
  theme_minimal() +
  labs(
    title = "Forest Plot of Adjusted Odds Ratios (aOR)",
    subtitle = "Estimates > 1 indicate higher adjusted odds of a higher obesity level",
    x = "Adjusted Odds Ratio (95% CI)",
    y = "Predictor"
  ) +
  scale_x_log10()

ggsave("output/figures/fig4_forest_plot.png", p_forest, width = 8, height = 5)

# Fig 6: Supplementary binary logistic forest plot (course-aligned benchmark)
binary_res <- read.csv("output/tables/table4_binary_logit.csv") %>%
  filter(term != "(Intercept)")

p_forest_binary <- ggplot(binary_res, aes(y = reorder(term, estimate), x = estimate, xmin = conf.low, xmax = conf.high)) +
  geom_point(color = "darkgreen", size = 2.8) +
  geom_errorbar(width = 0.2, color = "darkgreen") +
  geom_vline(xintercept = 1, linetype = "dashed", color = "blue", linewidth = 1) +
  theme_minimal() +
  labs(
    title = "Supplementary Binary Logistic Model: Odds Ratios",
    subtitle = "Obesity vs Non-Obesity (robustness check)",
    x = "Odds Ratio (95% CI)",
    y = "Covariate"
  ) +
  scale_x_log10()

ggsave("output/figures/fig6_binary_forest_plot.png", p_forest_binary, width = 8, height = 5)

print("Step 5 Advanced Visualization completed.")
