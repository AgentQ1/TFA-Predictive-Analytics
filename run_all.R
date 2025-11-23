# ===============================================================================
# TEACH FOR AMERICA - QUICK START GUIDE
# Run this script to execute the complete analysis
# ===============================================================================

# STEP 1: Install required packages (run once)
# ------------------------------------------------------------------------------
install_if_missing <- function(packages) {
  new_packages <- packages[!(packages %in% installed.packages()[,"Package"])]
  if(length(new_packages)) install.packages(new_packages)
}

required_packages <- c(
  "readxl", "caret", "fastDummies", "dplyr", "ggplot2", 
  "corrplot", "e1071", "tidyr", "knitr", "pROC", 
  "gridExtra", "rmarkdown"
)

cat("Installing required packages...\n")
install_if_missing(required_packages)
cat("✓ All packages installed!\n\n")

# STEP 2: Set working directory
# ------------------------------------------------------------------------------
# IMPORTANT: Update this to your actual file location
setwd("/Users/agentq/Downloads")
cat("Working directory:", getwd(), "\n\n")

# STEP 3: Run the main analysis
# ------------------------------------------------------------------------------
cat("=" , rep("=", 70), "\n", sep="")
cat("RUNNING MAIN ANALYSIS\n")
cat(rep("=", 70), "\n", sep="")
cat("This will take a few minutes...\n\n")

source("tfa_analysis.R")

cat("\n✓ Analysis complete!\n")
cat("  - Predictions saved to: tfa_predictions.csv\n")
cat("  - Model saved to: tfa_svm_model.rds\n\n")

# STEP 4: Generate HTML Report (optional)
# ------------------------------------------------------------------------------
cat("\n", rep("=", 70), "\n", sep="")
cat("GENERATING COMPREHENSIVE REPORT\n")
cat(rep("=", 70), "\n", sep="")

tryCatch({
  rmarkdown::render("tfa_report.Rmd", quiet = TRUE)
  cat("✓ Report generated: tfa_report.html\n")
}, error = function(e) {
  cat("⚠ Report generation failed. You can generate it manually in RStudio.\n")
  cat("Error:", e$message, "\n")
})

# STEP 5: Generate Presentation (optional)
# ------------------------------------------------------------------------------
cat("\n", rep("=", 70), "\n", sep="")
cat("GENERATING PRESENTATION SLIDES\n")
cat(rep("=", 70), "\n", sep="")

tryCatch({
  rmarkdown::render("tfa_presentation.Rmd", quiet = TRUE)
  cat("✓ Presentation generated: tfa_presentation.html\n")
}, error = function(e) {
  cat("⚠ Presentation generation failed. You can generate it manually in RStudio.\n")
  cat("Error:", e$message, "\n")
})

# STEP 6: Summary
# ------------------------------------------------------------------------------
cat("\n\n", rep("=", 70), "\n", sep="")
cat("ALL TASKS COMPLETED!\n")
cat(rep("=", 70), "\n", sep="")
cat("\nGenerated files:\n")
cat("  1. tfa_predictions.csv      - Test set predictions with probabilities\n")
cat("  2. tfa_svm_model.rds         - Trained SVM model for deployment\n")
cat("  3. tfa_report.html           - Comprehensive analysis report\n")
cat("  4. tfa_presentation.html     - Executive presentation slides\n")
cat("\nNext steps:\n")
cat("  - Open tfa_report.html in your web browser\n")
cat("  - Review tfa_presentation.html for key findings\n")
cat("  - Use tfa_predictions.csv to see model predictions\n")
cat("  - Deploy tfa_svm_model.rds for scoring new candidates\n")
cat("\n", rep("=", 70), "\n", sep="")
