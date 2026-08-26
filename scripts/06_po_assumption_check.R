# STEP 6: Formal proportional odds assumption check
source("scripts/00_setup.R")

run_po_assumption_check <- function(
    clean_data_path = "data/processed/obesity_clean.rds",
    model_path = "data/processed/model_main.rds",
    log_path = "output/logs/06_po_assumption_log.txt",
    table_path = "output/tables/table5_po_assumption_test.csv") {

  clean_data <- readRDS(clean_data_path)
  model_main <- readRDS(model_path)

  primary_formula <- NObeyesdad ~ Age + Gender + FAVC + FCVC + CAEC + FAF +
    TUE + family_history_with_overweight + SMOKE + CALC + SCC + NCP + CH2O +
    MTRANS

  result <- data.frame()
  method <- "none"
  extra_lines <- character()

  if (requireNamespace("ordinal", quietly = TRUE)) {
    model_clm <- ordinal::clm(primary_formula, data = clean_data, link = "logit")
    score <- ordinal::nominal_test(model_clm)
    score_df <- as.data.frame(score)
    score_df$term <- rownames(score_df)
    result <- data.frame(
      term = score_df$term,
      logLik = score_df$logLik,
      df = score_df$df,
      statistic = score_df$Chisq,
      p.value = score_df[["Pr(>Chisq)"]],
      method = "ordinal::clm nominal_test"
    )
    method <- "ordinal::clm nominal_test score test"
  } else if (requireNamespace("brant", quietly = TRUE)) {
    extra_warnings <- character()
    brant_print <- withCallingHandlers(
      capture.output(brant_result <- brant::brant(model_main)),
      warning = function(w) {
        extra_warnings <<- c(extra_warnings, conditionMessage(w))
        invokeRestart("muffleWarning")
      }
    )
    extra_lines <- c(brant_print, extra_warnings)
    brant_df <- as.data.frame(brant_result)
    brant_df$term <- rownames(brant_result)
    result <- data.frame(
      term = brant_df$term,
      logLik = NA_real_,
      df = brant_df$df,
      statistic = brant_df$X2,
      p.value = brant_df$probability,
      method = "brant::brant"
    )
    method <- "brant::brant"
  } else {
    model_multinom <- nnet::multinom(primary_formula, data = clean_data, trace = FALSE)
    ll_po <- as.numeric(logLik(model_main))
    ll_mn <- as.numeric(logLik(model_multinom))
    df_po <- as.numeric(attr(logLik(model_main), "df"))
    df_mn <- as.numeric(attr(logLik(model_multinom), "df"))
    stat <- 2 * (ll_mn - ll_po)
    df_diff <- df_mn - df_po
    result <- data.frame(
      term = "global",
      logLik = NA_real_,
      df = df_diff,
      statistic = stat,
      p.value = pchisq(stat, df_diff, lower.tail = FALSE),
      method = "nnet::multinom LR diagnostic"
    )
    method <- "nnet::multinom LR diagnostic; AIC not used"
  }

  dir.create(dirname(log_path), showWarnings = FALSE, recursive = TRUE)
  dir.create(dirname(table_path), showWarnings = FALSE, recursive = TRUE)
  write.csv(result, table_path, row.names = FALSE)

  sink(log_path)
  cat("=== Formal proportional odds assumption check ===\n")
  cat("Method:", method, "\n")
  if (length(extra_lines) > 0L) {
    cat(paste(extra_lines, collapse = "\n"), "\n")
  } else {
    print(result)
  }
  cat("\nInterpretation rule: global p < 0.05 indicates evidence against PO.\n")
  cat("AIC is not used as a formal test of the PO assumption.\n")
  sink()

  global_terms <- c("Overall", "model", "global", "Omnibus")
  global_idx <- which(tolower(result$term) %in% global_terms)
  global_p <- if (length(global_idx) > 0L) {
    result$p.value[global_idx[1L]]
  } else {
    NA_real_
  }

  if (!is.na(global_p) && global_p < 0.05 &&
      requireNamespace("ordinal", quietly = TRUE)) {
    ppo_terms <- result$term[which(result$p.value < 0.05)]
    ppo_terms <- setdiff(ppo_terms, global_terms)
    if (length(ppo_terms) > 0L) {
      ppo_log <- "output/logs/06_ppo_model_log.txt"
      dir.create(dirname(ppo_log), showWarnings = FALSE, recursive = TRUE)
      ppo_ok <- tryCatch({
        ppo_model <- ordinal::clm(
          primary_formula,
          data = clean_data,
          nominal = ppo_terms
        )
        sink(ppo_log)
        cat("=== Partial proportional odds model ===\n")
        print(summary(ppo_model))
        sink()
        TRUE
      }, error = function(e) {
        sink()
        writeLines(paste("PPO failed:", conditionMessage(e)), ppo_log)
        FALSE
      })
      if (!ppo_ok) {
        cat("PPO attempted and failed; polr limitation must be reported.\n")
      }
    }
  }

  invisible(result)
}

run_po_assumption_check()
