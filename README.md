# Lifestyle Factors and Obesity Severity

This repository contains a reproducible R analysis of cross-sectional
associations between lifestyle variables and ordered obesity-severity
categories. The primary model is a proportional-odds ordinal logistic model,
with binary and nominal-model checks for sensitivity. Results are associations
in the supplied records; they do not establish causes, treatment effects, or
individual-level health outcomes.

## Dataset

The bundled file is
`data/ObesityDataSet_raw_and_data_sinthetic.csv`. It is the UCI *Estimation of
Obesity Levels Based On Eating Habits and Physical Condition* dataset. The
repository analysis reads the first 500 rows and records that selection during
preprocessing. Dataset provenance, DOI, license, composition, and the exact
file attribution are documented in [`docs/data-source.md`](docs/data-source.md).

## Install and dependency check

Use R 4.5.x or a compatible recent R release. `MASS` and `nnet` are
recommended R packages; the analysis also requires minimum versions of
`tidyverse`, `tidymodels`, `broom`, and `brant`.

```powershell
Rscript requirements.R
Rscript requirements.R --install
```

The first command reports the dependency state without changing the
environment. The second explicitly requests installation or updates from
CRAN.

## Run the analysis

From the repository root, run the scripts in this order. The preprocessing
step creates ignored intermediate data under `data/processed/`; later steps
write ignored tables, figures, and logs under `output/`.

```r
source("scripts/01_preprocessing.R")
source("scripts/02_eda_tables_figs.R")
source("scripts/03_primary_modeling.R")
source("scripts/04_sensitivity_diagnostics.R")
source("scripts/06_po_assumption_check.R")
source("scripts/05_visualization.R")
```

The validation suite checks the preprocessing audit, model diagnostics,
sensitivity result, and documentation redlines:

```powershell
Rscript scripts/tests/run_validation.R
```

The command ends with `VALIDATION PASSED` after the analysis steps have
created their expected intermediate files. Main outputs include the primary
model table, binary sensitivity table, proportional-odds diagnostic table,
and corresponding logs and figures in `output/`.

## Interpretation and limits

- The design is cross-sectional and supports association statements only.
- Sparse category combinations can affect diagnostic stability; the formal
  proportional-odds check reports this limitation rather than treating the
  assumption as settled.
- The bundled CSV includes records with mixed provenance as described by UCI;
  this repository makes no stronger claim about the 500 selected rows.
- Model coefficients and tests are for statistical interpretation, not for
  predictive-performance claims or clinical decision-making.

The R scripts and focused tests are the maintained public implementation.
Generated outputs, processed objects, course materials, and local project
state are intentionally excluded from the public candidate.
