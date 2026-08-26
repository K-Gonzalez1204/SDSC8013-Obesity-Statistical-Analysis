source("scripts/tests/test_helpers.R")

clean_data <- readRDS("data/processed/obesity_clean.rds")
assert_true(nrow(clean_data) == 500L, "clean_data must contain exactly 500 rows")

assert_file("output/logs/01_data_audit_log.txt")
assert_contains(
  "output/logs/01_data_audit_log.txt",
  "first 500 rows selected from course-provided dataset",
  fixed = TRUE
)
assert_contains(
  "output/logs/01_data_audit_log.txt",
  "course-provided dataset",
  fixed = TRUE
)
assert_not_contains(
  "output/logs/01_data_audit_log.txt",
  "strictly real|completely real|non-synthetic",
  ignore.case = TRUE
)

cat("test_preprocessing PASSED\n")
