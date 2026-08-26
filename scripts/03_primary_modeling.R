# STEP 3: Primary Modeling & Diagnostics
source("scripts/00_setup.R")
clean_data <- readRDS("data/processed/obesity_clean.rds")

# Fit Proportional Odds Model (Ordinal Logistic Regression)
model_main <- polr(NObeyesdad ~ Age + Gender + FAVC + FCVC + CAEC + FAF + TUE + 
                   family_history_with_overweight + SMOKE + CALC + SCC + NCP + CH2O + MTRANS, 
                   data = clean_data, Hess = TRUE)

saveRDS(model_main, "data/processed/model_main.rds")

# Output summaries and extract ORs
sink("output/logs/03_model_diagnostics_log.txt")
cat("=== Step 3 Primary Model Summary ===\n")
print(summary(model_main))

cat("\n=== Extracting Odds Ratios (95% CI) ===\n")
res_tidy <- tidy(model_main, conf.int = TRUE, conf.level = 0.95, exponentiate = TRUE)
print(res_tidy)
sink()

write.csv(res_tidy, "output/tables/table2_primary_model.csv", row.names = FALSE)

print("Step 3 Primary Modeling completed.")
