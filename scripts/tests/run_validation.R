required_outputs <- c(
  "data/processed/obesity_clean.rds",
  "data/processed/model_main.rds",
  "output/logs/01_data_audit_log.txt",
  "output/logs/04_sensitivity_diagnostics_log.txt",
  "output/logs/06_po_assumption_log.txt",
  "output/tables/table4_binary_logit.csv",
  "output/tables/table5_po_assumption_test.csv"
)

if (!all(file.exists(required_outputs))) {
  analysis_scripts <- c(
    "scripts/01_preprocessing.R",
    "scripts/02_eda_tables_figs.R",
    "scripts/03_primary_modeling.R",
    "scripts/04_sensitivity_diagnostics.R",
    "scripts/06_po_assumption_check.R",
    "scripts/05_visualization.R"
  )
  for (analysis_script in analysis_scripts) {
    source(analysis_script)
  }
}

source("scripts/tests/test_preprocessing.R")
source("scripts/tests/test_po_assumption.R")
source("scripts/tests/test_sensitivity.R")
source("scripts/tests/test_redlines.R")

cat("VALIDATION PASSED\n")
