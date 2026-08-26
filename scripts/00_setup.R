# STEP 0: Environment & Initialization
set.seed(2025)

# Create folder structure
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
dir.create("output/logs", showWarnings = FALSE, recursive = TRUE)
dir.create("reports", showWarnings = FALSE, recursive = TRUE)
dir.create("scripts", showWarnings = FALSE, recursive = TRUE)

# Load required packages (Lab style: standard loading without wrapper packages)
library(tidyverse)
library(tidymodels)
library(MASS)
library(nnet)
library(broom)

print("Step 0 Initialization completed.")
