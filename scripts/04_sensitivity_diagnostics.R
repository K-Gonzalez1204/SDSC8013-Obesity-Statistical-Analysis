# STEP 4: Sensitivity Diagnostics
source("scripts/00_setup.R")
clean_data <- readRDS("data/processed/obesity_clean.rds")
model_main <- readRDS("data/processed/model_main.rds")

# Interaction Test
model_inter <- polr(NObeyesdad ~ Age + Gender + FAVC * FAF + FCVC + CAEC + TUE + 
                    family_history_with_overweight + SMOKE + CALC + SCC + NCP + CH2O + MTRANS, 
                    data = clean_data, Hess = TRUE)

# Supplementary Binary Logistic Regression (course-aligned robustness check)
binary_warnings <- character()
model_binary <- withCallingHandlers(
  glm(
    NObesity_binary ~ Age + Gender + FAVC + FCVC + CAEC + FAF + TUE +
      family_history_with_overweight + SMOKE + CALC + SCC + NCP + CH2O + MTRANS,
    data = clean_data,
    family = binomial(link = "logit")
  ),
  warning = function(w) {
    binary_warnings <<- c(binary_warnings, conditionMessage(w))
    invokeRestart("muffleWarning")
  }
)
binary_tidy_warnings <- character()
tidy_binary <- function() {
  withCallingHandlers(
    tidy(model_binary, conf.int = TRUE, conf.level = 0.95, exponentiate = TRUE),
    warning = function(w) {
      binary_tidy_warnings <<- c(binary_tidy_warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
}

# LRT
lrt_res <- anova(model_main, model_inter, test = "Chisq")

# Log diagnostics
sink("output/logs/04_sensitivity_diagnostics_log.txt")
cat("=== Likelihood Ratio Test (Main vs Interaction Model) ===\n")
print(lrt_res)

cat("\n=== Interaction LRT raw p-value ===\n")
print(lrt_res[[ncol(lrt_res)]][2])

cat("\n=== AIC comparison ===\n")
print(AIC(model_main, model_inter))

cat("\n=== Supplementary Binary Logistic Model Summary ===\n")
print(summary(model_binary))

cat("\n=== Supplementary Binary Logistic Odds Ratios (95% CI) ===\n")
binary_res <- tidy_binary()
print(binary_res)

cat("\n=== Binary model warnings ===\n")
all_binary_warnings <- c(binary_warnings, binary_tidy_warnings)
if (length(all_binary_warnings) > 0L) {
  cat(
    "glm.fit warnings captured:",
    sum(grepl("fitted probabilities", all_binary_warnings)),
    "\n"
  )
  cat(paste(unique(all_binary_warnings), collapse = "\n"), "\n")
} else {
  cat("none\n")
}
sink()

binary_res <- tidy_binary()
write.csv(binary_res, "output/tables/table4_binary_logit.csv", row.names = FALSE)

print("Step 4 Sensitivity Diagnostics completed.")
