# INSTALLATION & SETUP GUIDE
# Teach For America - Predictive Analytics Case Study

## Prerequisites

### 1. Install R
Download and install R from: https://cran.r-project.org/
- macOS: Download R-4.x.x.pkg
- Windows: Download R-4.x.x-win.exe
- Linux: Use package manager (e.g., `sudo apt-get install r-base`)

### 2. Install RStudio (Recommended)
Download from: https://posit.co/download/rstudio-desktop/
- Provides better interface for R programming
- Required for knitting R Markdown documents
- Free desktop version is sufficient

## Quick Start (3 Steps)

### Step 1: Install Required R Packages

Open R or RStudio and run:

```r
# Install all required packages at once
install.packages(c(
  "readxl",        # Read Excel files
  "caret",         # Machine learning
  "fastDummies",   # Dummy variables
  "dplyr",         # Data manipulation
  "ggplot2",       # Visualization
  "corrplot",      # Correlation plots
  "e1071",         # SVM algorithm
  "tidyr",         # Data tidying
  "knitr",         # Report generation
  "pROC",          # ROC analysis
  "gridExtra",     # Plot arrangement
  "rmarkdown"      # R Markdown
))
```

This may take 5-10 minutes depending on your internet connection.

### Step 2: Set Up Your Working Directory

```r
# Option A: Use RStudio
# File > Open Project > Navigate to Downloads folder

# Option B: Set manually in R
setwd("/Users/agentq/Downloads")  # macOS/Linux
# or
setwd("C:/Users/YourName/Downloads")  # Windows
```

### Step 3: Run the Analysis

```r
# Option 1: Run everything at once
source("run_all.R")

# Option 2: Run just the analysis
source("tfa_analysis.R")

# Option 3: Create visualizations
source("create_visualizations.R")
```

## Detailed Setup

### File Structure

Your Downloads folder should contain:
```
Downloads/
├── 418715.xlsx                    # Data file (provided)
├── tfa_analysis.R                 # Main analysis script
├── tfa_report.Rmd                 # Report document
├── tfa_presentation.Rmd           # Presentation slides
├── create_visualizations.R        # Visualization script
├── run_all.R                      # Run everything
├── README.md                      # Documentation
├── EXECUTIVE_SUMMARY.md           # Summary
└── INSTALL_GUIDE.md               # This file
```

### Generating Reports

#### HTML Report (Comprehensive Analysis)
```r
# In RStudio:
# 1. Open tfa_report.Rmd
# 2. Click "Knit" button at top
# OR
rmarkdown::render("tfa_report.Rmd")
```

#### HTML Presentation (Executive Slides)
```r
# In RStudio:
# 1. Open tfa_presentation.Rmd
# 2. Click "Knit" button at top
# OR
rmarkdown::render("tfa_presentation.Rmd")
```

## Troubleshooting

### Issue: Package Installation Fails

**Solution 1**: Install packages one at a time
```r
install.packages("readxl")
install.packages("caret")
# ... etc
```

**Solution 2**: Check CRAN mirror
```r
# Try different mirror
chooseCRANmirror()
# Select mirror close to your location
```

**Solution 3**: Install dependencies
```r
# Some packages require system dependencies
# macOS: Install Xcode Command Line Tools
# In Terminal: xcode-select --install

# Linux: Install build essentials
# sudo apt-get install build-essential
```

### Issue: "Cannot open file '418715.xlsx'"

**Solution**: Verify file location
```r
# Check current directory
getwd()

# List files in directory
list.files()

# Change to correct directory
setwd("/path/to/correct/folder")
```

### Issue: R Markdown Knitting Fails

**Solution 1**: Install additional dependencies
```r
install.packages(c("rmarkdown", "knitr"))
```

**Solution 2**: For PDF output (optional)
```r
install.packages("tinytex")
tinytex::install_tinytex()
```

**Solution 3**: Check pandoc
```r
# Verify pandoc is installed
rmarkdown::pandoc_version()

# If not found, install RStudio (includes pandoc)
```

### Issue: Memory Error During Model Training

**Solution**: Reduce tuning grid
```r
# In tfa_analysis.R, change:
tuneLength = 10  # to
tuneLength = 5

# Or reduce data size for testing
train_data <- train_data[1:10000, ]
```

### Issue: Slow Performance

**Solution 1**: Use parallel processing
```r
library(parallel)
library(doParallel)

# Set up parallel backend
cl <- makeCluster(detectCores() - 1)
registerDoParallel(cl)

# Run training (will use multiple cores)
# ... train model ...

# Stop cluster when done
stopCluster(cl)
```

**Solution 2**: Reduce cross-validation folds
```r
# Change from 10-fold to 5-fold
trControl = trainControl(method = "cv", number = 5)
```

## Verification

### Test Your Setup

Run this verification script:

```r
# Verification Script
cat("=" , rep("=", 60), "\n", sep="")
cat("SETUP VERIFICATION\n")
cat(rep("=", 60), "\n", sep="")

# 1. Check R version
cat("\n1. R Version:\n")
print(R.version.string)

# 2. Check working directory
cat("\n2. Working Directory:\n")
print(getwd())

# 3. Check if data file exists
cat("\n3. Data File:\n")
if (file.exists("418715.xlsx")) {
  cat("✓ Found: 418715.xlsx\n")
} else {
  cat("✗ NOT FOUND: 418715.xlsx\n")
  cat("  Please ensure data file is in working directory\n")
}

# 4. Check required packages
cat("\n4. Required Packages:\n")
required_pkgs <- c("readxl", "caret", "fastDummies", "dplyr", 
                   "ggplot2", "e1071", "rmarkdown")

for (pkg in required_pkgs) {
  if (requireNamespace(pkg, quietly = TRUE)) {
    cat("  ✓", pkg, "\n")
  } else {
    cat("  ✗", pkg, "(NOT INSTALLED)\n")
  }
}

cat("\n", rep("=", 60), "\n", sep="")
cat("If all checks passed, you're ready to run the analysis!\n")
cat(rep("=", 60), "\n", sep="")
```

Save this as `verify_setup.R` and run it.

## Next Steps

Once setup is complete:

1. **Run Analysis**: `source("tfa_analysis.R")`
2. **View Results**: Check console output and generated CSV files
3. **Generate Report**: Knit `tfa_report.Rmd`
4. **Create Slides**: Knit `tfa_presentation.Rmd`
5. **Visualizations**: Run `create_visualizations.R`

## System Requirements

### Minimum
- **RAM**: 4 GB
- **Storage**: 500 MB free space
- **Processor**: Dual-core CPU
- **Time**: 5-10 minutes for full analysis

### Recommended
- **RAM**: 8 GB or more
- **Storage**: 1 GB free space
- **Processor**: Quad-core CPU
- **Time**: 2-3 minutes for full analysis

## Getting Help

### Resources
1. **R Documentation**: `?function_name` in R console
2. **Package Help**: `help(package = "caret")`
3. **Online Resources**:
   - R for Data Science: https://r4ds.had.co.nz/
   - Caret Package: http://topepo.github.io/caret/
   - Stack Overflow: https://stackoverflow.com/questions/tagged/r

### Common Commands
```r
# Get help on a function
?train
?predict

# See package documentation
help(package = "caret")

# View function source code
getAnywhere(train)

# Check package version
packageVersion("caret")

# Update all packages
update.packages(ask = FALSE)
```

## Platform-Specific Notes

### macOS
- May need to install Xcode Command Line Tools
- Some packages compile from source (slower)
- Terminal: `xcode-select --install`

### Windows
- May need Rtools for package compilation
- Download from: https://cran.r-project.org/bin/windows/Rtools/
- Add to PATH during installation

### Linux
- May need additional system libraries
- Ubuntu/Debian: `sudo apt-get install libxml2-dev libssl-dev libcurl4-openssl-dev`
- Fedora/RHEL: `sudo yum install libxml2-devel openssl-devel curl-devel`

## Performance Tips

### Speed Up Package Installation
```r
# Use binary packages when available (Windows/macOS)
options(pkgType = "binary")

# Install packages in parallel
install.packages(c("pkg1", "pkg2"), Ncpus = 4)
```

### Speed Up Model Training
```r
# Use parallel processing
library(doParallel)
cl <- makeCluster(4)  # Use 4 cores
registerDoParallel(cl)

# Reduce tuning grid
tuneLength = 5  # Instead of 10

# Use stratified sampling
train_index <- createDataPartition(y, p = 0.8, list = FALSE)
```

### Reduce Memory Usage
```r
# Remove large objects after use
rm(large_object)
gc()  # Garbage collection

# Read data in chunks (if needed)
library(data.table)
fread("large_file.csv", nrows = 10000)
```

## Success Checklist

Before running analysis, verify:
- [ ] R installed (version 4.0+)
- [ ] RStudio installed (recommended)
- [ ] All required packages installed
- [ ] Data file (418715.xlsx) in working directory
- [ ] Working directory set correctly
- [ ] Sufficient disk space (~1 GB)
- [ ] Sufficient RAM (~4 GB minimum)

Once complete:
- [ ] Analysis script runs without errors
- [ ] Predictions CSV file generated
- [ ] Model RDS file saved
- [ ] Report HTML generated (optional)
- [ ] Presentation HTML generated (optional)
- [ ] Visualizations created (optional)

## Support

If you encounter issues not covered here:
1. Check R console for specific error messages
2. Search error message on Stack Overflow
3. Review README.md for additional context
4. Check EXECUTIVE_SUMMARY.md for methodology details

---

**Ready to Start?**

Run this command to begin:
```r
source("run_all.R")
```

Good luck with your analysis! 🚀
