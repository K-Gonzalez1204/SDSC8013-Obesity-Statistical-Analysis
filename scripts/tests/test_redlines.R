source("scripts/tests/test_helpers.R")

public_doc_files <- c(
  "README.md",
  "docs/data-source.md"
)

historical_doc_files <- c(
  "docs/course/SOURCE.md",
  "docs/course/methods.md",
  "docs/analysis/final_analysis_report.md",
  "docs/analysis/summary_of_outputs.md"
)

doc_files <- c(public_doc_files, historical_doc_files[file.exists(historical_doc_files)])

forbidden <- c(
  "strictly real observational",
  "completely real non-synthetic",
  "real observations",
  "Excluded synthetic",
  "retained only empirical",
  "protective effect",
  "protective factor",
  "buffering",
  "0.899",
  "0.884",
  "accuracy",
  "AUC",
  "train/test"
)

for (f in doc_files) {
  assert_file(f)
  for (pattern in forbidden) {
    assert_not_contains(f, pattern, ignore.case = TRUE)
  }
}

for (f in c("docs/course/methods.md", "docs/analysis/final_analysis_report.md")) {
  if (file.exists(f)) {
    assert_not_contains(
      f,
      "AIC comparison with Multinomial baseline",
      fixed = TRUE
    )
    assert_contains(f, "0.8836372", fixed = TRUE)
  }
}

assert_contains(
  "docs/data-source.md",
  "column reordering",
  fixed = TRUE
)
assert_contains(
  "docs/data-source.md",
  "line-ending normalization",
  fixed = TRUE
)
assert_contains(
  "docs/data-source.md",
  "https://creativecommons.org/licenses/by/4.0/",
  fixed = TRUE
)

assert_not_contains(
  "scripts/05_visualization.R",
  "Risk Factor",
  fixed = TRUE
)
assert_not_contains(
  "scripts/05_visualization.R",
  "higher risk",
  fixed = TRUE
)

cat("test_redlines PASSED\n")
