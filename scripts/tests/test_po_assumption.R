source("scripts/tests/test_helpers.R")

assert_file("output/logs/06_po_assumption_log.txt")
assert_file("output/tables/table5_po_assumption_test.csv")

po_table <- read.csv(
  "output/tables/table5_po_assumption_test.csv",
  stringsAsFactors = FALSE
)
assert_true("term" %in% names(po_table), "po table missing term column")
assert_true("p.value" %in% names(po_table), "po table missing p.value column")
assert_true("method" %in% names(po_table), "po table missing method column")
assert_true(nrow(po_table) >= 1L, "po table must have at least one row")
assert_true(
  any(!is.na(po_table$p.value)),
  "po table must contain at least one p value"
)

log_lines <- paste(
  readLines("output/logs/06_po_assumption_log.txt", warn = FALSE),
  collapse = "\n"
)
assert_true(
  grepl("score test|Brant|LR diagnostic", log_lines, ignore.case = TRUE),
  "po log must identify the actual diagnostic method"
)
assert_true(
  grepl("AIC is not used", log_lines, fixed = TRUE),
  "po log must state AIC is not used"
)

cat("test_po_assumption PASSED\n")
