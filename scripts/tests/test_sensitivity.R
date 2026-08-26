source("scripts/tests/test_helpers.R")

assert_file("output/logs/04_sensitivity_diagnostics_log.txt")
assert_file("output/tables/table4_binary_logit.csv")

log_lines <- paste(
  readLines("output/logs/04_sensitivity_diagnostics_log.txt", warn = FALSE),
  collapse = "\n"
)
assert_true(
  grepl("0.8836372", log_lines, fixed = TRUE),
  "interaction p must be the raw LRT value 0.8836372"
)
assert_contains(
  "output/logs/04_sensitivity_diagnostics_log.txt",
  "^\\[1\\] 0\\.8836372$"
)
assert_not_contains(
  "output/logs/04_sensitivity_diagnostics_log.txt",
  "If Proportional Odds AIC",
  fixed = TRUE
)
assert_not_contains(
  "output/logs/04_sensitivity_diagnostics_log.txt",
  "PO assumption holds well",
  fixed = TRUE
)

cat("test_sensitivity PASSED\n")
