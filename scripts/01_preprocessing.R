# STEP 1: Data Preprocessing & Variable Engineering
source("scripts/00_setup.R")

# First 500 rows selected from the course-provided dataset
course_data_path <- "data/ObesityDataSet_raw_and_data_sinthetic.csv"
raw_data <- read.csv(course_data_path, nrows = 500)

clean_data <- raw_data %>%
  # Drop Height & Weight to avoid over-adjustment bias
  dplyr::select(-Height, -Weight) %>%
  mutate(
    # Convert response to ordered factor
    NObeyesdad = factor(NObeyesdad, 
                        levels = c("Insufficient_Weight", "Normal_Weight", "Overweight_Level_I", 
                                   "Overweight_Level_II", "Obesity_Type_I", "Obesity_Type_II", "Obesity_Type_III"),
                        ordered = TRUE),
    
    # Set reference lines for discrete predictors
    Gender = relevel(factor(Gender), ref = "Female"),
    FAVC = relevel(factor(FAVC), ref = "no"),
    family_history_with_overweight = relevel(factor(family_history_with_overweight), ref = "no"),
    
    # Convert remaining strings to factors
  CAEC = factor(CAEC, levels = c("no", "Sometimes", "Frequently", "Always"), ordered = TRUE),
    SMOKE = factor(SMOKE),
    CALC = factor(CALC),
    SCC = factor(SCC),
    
    # Merge sparse transport categories into 'Other'
    MTRANS = factor(ifelse(MTRANS %in% c("Bike", "Motorbike"), "Other", MTRANS)),

    # Supplementary binary outcome for course-aligned robustness analysis
    NObesity_binary = factor(
      ifelse(NObeyesdad %in% c("Obesity_Type_I", "Obesity_Type_II", "Obesity_Type_III"), "Obesity", "Non_Obesity"),
      levels = c("Non_Obesity", "Obesity")
    )
  )

# 存一份清洗好的.rds文件用来跑主干模型时调用
saveRDS(clean_data, "data/processed/obesity_clean.rds")

sink("output/logs/01_data_audit_log.txt")
cat("=== Data audit ===\n")
cat("Source: course-provided dataset\n")
cat("Source path:", course_data_path, "\n")
cat("Selection: first 500 rows selected from course-provided dataset\n")
cat("Composition claim: none; synthetic/empirical split is not asserted\n")
cat("Row count:", nrow(clean_data), "\n")
cat("\nOutcome counts:\n")
print(table(clean_data$NObeyesdad))
cat("\nCategorical predictor counts:\n")
cat_cols <- c(
  "Gender", "FAVC", "FCVC", "CAEC", "SMOKE", "CALC", "SCC",
  "MTRANS", "family_history_with_overweight"
)
for (col in cat_cols) {
  counts <- table(clean_data[[col]])
  cat("\n", col, ":\n", sep = "")
  print(counts)
  sparse <- names(counts)[as.integer(counts) < 5L]
  if (length(sparse) > 0L) {
    cat("Sparse levels (<5):", paste(sparse, collapse = ", "), "\n")
  }
}
sink()

print("Step 1 Preprocessing completed. Clean data saved.")
