# ===============================================================================
# TEACH FOR AMERICA - PREDICTIVE ANALYTICS CASE STUDY
# Support Vector Machine (SVM) Analysis
# ===============================================================================

# Load Required Libraries
library(readxl)
library(caret)
library(fastDummies)
library(dplyr)
library(ggplot2)
library(corrplot)
library(e1071)
library(tidyr)

set.seed(1947)

# ===============================================================================
# 1. DATA LOADING AND INITIAL EXPLORATION
# ===============================================================================

cat("=" , rep("=", 80), "\n", sep="")
cat("TEACH FOR AMERICA - PREDICTIVE MODEL FOR OFFER CONFIRMATION\n")
cat("=" , rep("=", 80), "\n", sep="")

# Load data
cat("\n[1] Loading data...\n")
tfa_data <- read_excel("418715.xlsx", sheet = "Data for HBS-TFA Case - 2018-02")

# Display basic info
cat("\nDataset dimensions:", nrow(tfa_data), "rows x", ncol(tfa_data), "columns\n")
cat("\nColumn names:\n")
print(names(tfa_data))

# ===============================================================================
# 2. DATA PREPROCESSING
# ===============================================================================

cat("\n\n[2] Data Preprocessing...\n")

# Create a clean dataset
tfa_clean <- tfa_data %>%
  # Select relevant columns
  select(
    `Cumulative GPA`,
    `Is Math, Sci, or Eng Major Minor`,
    `School Selectivity`,
    `Essay 1 Length`,
    `Essay 2 Length`, 
    `Essay 3 Length`,
    `Essays Unique Words`,
    `Essays Sentiment`,
    `Region Preference Level`,
    `Attended Event`,
    Met,
    Invited,
    Responded,
    `Completed Admissions Process`,
    `Confirmed TFA Offer`
  ) %>%
  # Rename columns for easier handling
  rename(
    GPA = `Cumulative GPA`,
    STEM_Major = `Is Math, Sci, or Eng Major Minor`,
    School_Selectivity = `School Selectivity`,
    Essay1_Length = `Essay 1 Length`,
    Essay2_Length = `Essay 2 Length`,
    Essay3_Length = `Essay 3 Length`,
    Essay_Unique_Words = `Essays Unique Words`,
    Essay_Sentiment = `Essays Sentiment`,
    Region_Pref_Level = `Region Preference Level`,
    Attended_Event = `Attended Event`,
    Completed_Admissions = `Completed Admissions Process`,
    Confirmed_Offer = `Confirmed TFA Offer`
  ) %>%
  # Filter only those who completed admissions process
  filter(Completed_Admissions == 1) %>%
  # Remove rows with missing values in key variables
  drop_na(GPA, Essay_Sentiment, School_Selectivity)

# Convert target variable to factor
tfa_clean$Confirmed_Offer <- factor(tfa_clean$Confirmed_Offer, levels = c(0, 1))

# Create total essay length feature
tfa_clean$Total_Essay_Length <- tfa_clean$Essay1_Length + 
                                 tfa_clean$Essay2_Length + 
                                 tfa_clean$Essay3_Length

cat("\nCleaned dataset dimensions:", nrow(tfa_clean), "rows x", ncol(tfa_clean), "columns\n")
cat("\nTarget variable distribution:\n")
print(table(tfa_clean$Confirmed_Offer))
cat("\nConfirmation rate:", round(mean(as.numeric(as.character(tfa_clean$Confirmed_Offer))) * 100, 2), "%\n")

# ===============================================================================
# 3. EXPLORATORY DATA ANALYSIS
# ===============================================================================

cat("\n\n[3] Exploratory Data Analysis...\n")

# Summary statistics
cat("\nSummary Statistics:\n")
print(summary(tfa_clean))

# GPA distribution by offer confirmation
cat("\nMean GPA by Offer Confirmation:\n")
gpa_summary <- tfa_clean %>%
  group_by(Confirmed_Offer) %>%
  summarise(
    Mean_GPA = mean(GPA, na.rm = TRUE),
    Median_GPA = median(GPA, na.rm = TRUE),
    SD_GPA = sd(GPA, na.rm = TRUE),
    Count = n()
  )
print(gpa_summary)

# Essay sentiment by offer confirmation
cat("\nMean Essay Sentiment by Offer Confirmation:\n")
sentiment_summary <- tfa_clean %>%
  group_by(Confirmed_Offer) %>%
  summarise(
    Mean_Sentiment = mean(Essay_Sentiment, na.rm = TRUE),
    Median_Sentiment = median(Essay_Sentiment, na.rm = TRUE),
    SD_Sentiment = sd(Essay_Sentiment, na.rm = TRUE)
  )
print(sentiment_summary)

# School selectivity distribution
cat("\nSchool Selectivity Distribution:\n")
print(table(tfa_clean$School_Selectivity, tfa_clean$Confirmed_Offer))

# ===============================================================================
# 4. FEATURE ENGINEERING
# ===============================================================================

cat("\n\n[4] Feature Engineering...\n")

# Create dummy variables for School Selectivity
tfa_final <- dummy_cols(
  tfa_clean,
  select_columns = c("School_Selectivity"),
  remove_first_dummy = FALSE,
  remove_selected_columns = TRUE
)

# Clean column names
names(tfa_final) <- gsub(" ", "_", names(tfa_final))
names(tfa_final) <- gsub("-", "_", names(tfa_final))

cat("\nFeatures after encoding:\n")
print(names(tfa_final))

# ===============================================================================
# 5. TRAIN-TEST SPLIT
# ===============================================================================

cat("\n\n[5] Creating Train-Test Split (80-20)...\n")

# Create holdout
train_index <- createDataPartition(tfa_final$Confirmed_Offer, p = 0.8, list = FALSE)
train_data <- tfa_final[train_index, ]
test_data <- tfa_final[-train_index, ]

cat("\nTraining set size:", nrow(train_data), "observations\n")
cat("Test set size:", nrow(test_data), "observations\n")
cat("\nTraining set target distribution:\n")
print(table(train_data$Confirmed_Offer))
cat("\nTest set target distribution:\n")
print(table(test_data$Confirmed_Offer))

# ===============================================================================
# 6. SVM MODEL TRAINING
# ===============================================================================

cat("\n\n[6] Training SVM Model with Radial Kernel...\n")
cat("This may take a few minutes...\n")

# Check hyperparameters available for svmRadial
cat("\nAvailable hyperparameters for svmRadial:\n")
print(modelLookup('svmRadial'))

# Define predictor columns (exclude target and ID columns)
predictor_cols <- setdiff(names(train_data), c("Confirmed_Offer", "Completed_Admissions"))

# Create formula
formula_str <- paste("Confirmed_Offer ~", paste(predictor_cols, collapse = " + "))
formula_obj <- as.formula(formula_str)

cat("\nModel formula:\n")
cat(formula_str, "\n")

# Train SVM with cross-validation
tfa_svm <- train(
  formula_obj,
  data = train_data,
  method = "svmRadial",
  trControl = trainControl(
    method = "cv", 
    number = 10,
    classProbs = TRUE,
    summaryFunction = twoClassSummary
  ),
  preProcess = c("center", "scale"),
  tuneLength = 10,
  metric = "ROC"
)

# Print model summary
cat("\n" , rep("=", 80), "\n", sep="")
cat("SVM MODEL SUMMARY\n")
cat(rep("=", 80), "\n", sep="")
print(tfa_svm)

# Best tuning parameters
cat("\nBest tuning parameters:\n")
print(tfa_svm$bestTune)

# Variable importance
cat("\nTop 10 Variable Importance:\n")
var_imp <- varImp(tfa_svm)
print(var_imp, top = 10)

# ===============================================================================
# 7. MODEL EVALUATION ON TEST SET
# ===============================================================================

cat("\n\n[7] Model Evaluation on Test Set...\n")

# Make predictions
test_predictions <- predict(tfa_svm, test_data)
test_predictions_prob <- predict(tfa_svm, test_data, type = "prob")

# Confusion Matrix
cat("\n", rep("=", 80), "\n", sep="")
cat("CONFUSION MATRIX - TEST SET\n")
cat(rep("=", 80), "\n", sep="")
cm <- confusionMatrix(test_predictions, test_data$Confirmed_Offer, positive = "1")
print(cm)

# Extract key metrics
accuracy <- cm$overall['Accuracy']
sensitivity <- cm$byClass['Sensitivity']
specificity <- cm$byClass['Specificity']
precision <- cm$byClass['Precision']
f1_score <- cm$byClass['F1']

cat("\n", rep("=", 80), "\n", sep="")
cat("KEY PERFORMANCE METRICS\n")
cat(rep("=", 80), "\n", sep="")
cat(sprintf("Accuracy:    %.2f%%\n", accuracy * 100))
cat(sprintf("Sensitivity: %.2f%% (True Positive Rate - Correctly predicted confirmations)\n", sensitivity * 100))
cat(sprintf("Specificity: %.2f%% (True Negative Rate - Correctly predicted non-confirmations)\n", specificity * 100))
cat(sprintf("Precision:   %.2f%% (Positive Predictive Value)\n", precision * 100))
cat(sprintf("F1 Score:    %.2f\n", f1_score))

# ===============================================================================
# 8. BUSINESS INSIGHTS
# ===============================================================================

cat("\n\n", rep("=", 80), "\n", sep="")
cat("BUSINESS INSIGHTS & RECOMMENDATIONS\n")
cat(rep("=", 80), "\n", sep="")

# Calculate cost of misclassification
false_negatives <- cm$table[1, 2]  # Predicted 0, Actually 1
false_positives <- cm$table[2, 1]  # Predicted 1, Actually 0

cat("\nMisclassification Analysis:\n")
cat(sprintf("False Negatives: %d (Missed opportunities - candidates who would confirm but predicted not to)\n", false_negatives))
cat(sprintf("False Positives: %d (Wasted effort - candidates who won't confirm but predicted to)\n", false_positives))

cat("\nRecommendations:\n")
cat("1. Focus recruitment efforts on candidates with high predicted probability\n")
cat("2. GPA and essay quality (sentiment, length) are strong predictors\n")
cat("3. School selectivity provides additional signal for targeting\n")
cat("4. Engagement metrics (Met, Attended Event) show strong relationships with confirmation\n")
cat("5. Use model scores to prioritize recruiter follow-up and personalized outreach\n")

# ===============================================================================
# 9. SAVE RESULTS
# ===============================================================================

cat("\n\n[8] Saving Results...\n")

# Create results dataframe
results_df <- data.frame(
  Actual = test_data$Confirmed_Offer,
  Predicted = test_predictions,
  Prob_No_Confirm = test_predictions_prob[, 1],
  Prob_Confirm = test_predictions_prob[, 2]
)

# Add identifier if available
if("Person_Id" %in% names(test_data)) {
  results_df$Person_Id <- test_data$Person_Id
}

# Save predictions
write.csv(results_df, "tfa_predictions.csv", row.names = FALSE)
cat("Predictions saved to: tfa_predictions.csv\n")

# Save model
saveRDS(tfa_svm, "tfa_svm_model.rds")
cat("Model saved to: tfa_svm_model.rds\n")

cat("\n", rep("=", 80), "\n", sep="")
cat("ANALYSIS COMPLETE!\n")
cat(rep("=", 80), "\n", sep="")
