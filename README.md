METABRICPredictor
================

# METABRICPredictor

## Overview

METABRICPredictor is an R package developed to predict five-year overall
survival in breast cancer patients using clinical, gene expression and
treatment-related features from the METABRIC dataset.

The package provides two Random Forest prediction models:

- **Baseline Model:** Uses clinical and gene expression features.
- **Treatment-Extended Model:** Uses clinical, gene expression and
  treatment-related features.

Both models return predicted survival class labels: `Negative` or
`Positive`.

## Installation

Install the package from GitHub using:

``` r
# Install remotes if necessary
install.packages("remotes")

# Install METABRICPredictor
remotes::install_github("Runyu24/METABRICPredictor")
```

## Usage

Load the package:

``` r
library(METABRICPredictor)
```

### 1. Baseline Model

The baseline model uses 18 clinical and gene expression features.

``` r
baseline_data <- readRDS(
  system.file(
    "extdata",
    "baseline_test_data.rds",
    package = "METABRICPredictor"
  )
)

baseline_predictions <- predict_baseline(baseline_data)

head(baseline_predictions)
table(baseline_predictions)
```

### 2. Treatment-Extended Model

The treatment-extended model uses 22 features, including four additional
treatment-related variables.

``` r
treatment_data <- readRDS(
  system.file(
    "extdata",
    "treatment_test_data.rds",
    package = "METABRICPredictor"
  )
)

treatment_predictions <- predict_treatment(treatment_data)

head(treatment_predictions)
table(treatment_predictions)
```

Both functions accept a data frame containing the required feature
columns and return predicted class labels: `Negative` or `Positive`.

### 1. Baseline Model

The baseline model requires 18 clinical and gene expression features.

``` r
# Example input data
data_baseline <- your_baseline_data

# Generate predictions
baseline_predictions <- predict_baseline(data_baseline)

# View predictions
head(baseline_predictions)
```

### 2. Treatment-Extended Model

The treatment-extended model requires 22 features, including the four
additional treatment variables:

- Type of breast surgery
- Chemotherapy
- Hormone therapy
- Radiotherapy

``` r
# Example input data
data_treatment <- your_treatment_data

# Generate predictions
treatment_predictions <- predict_treatment(data_treatment)

# View predictions
head(treatment_predictions)
```

Both functions accept a data frame containing the required feature
columns and return a vector of predicted class labels.

## Model Performance

Both models were evaluated on the test dataset using the Area Under the
Precision-Recall Curve (AUPRC) and the Area Under the ROC Curve (AUROC).

| Model                    |  AUPRC |  AUROC |
|--------------------------|-------:|-------:|
| Baseline Model           | 0.5012 | 0.7924 |
| Treatment-Extended Model | 0.5249 | 0.7915 |

The Treatment-Extended Model achieved a higher AUPRC (0.5249
vs. 0.5012), while both models showed similar AUROC values. This
suggests that adding treatment-related features improved
precision-recall performance, although overall discrimination remained
comparable. \## Input Requirements

Input data must be provided as a data frame containing all required
model features.

- Baseline Model: 18 features.
- Treatment-Extended Model: 22 features.
- Feature names must match the model requirements.
- Categorical variables must use valid categories.

## Package Contents

- `R/`: Prediction functions.
- `man/`: Function documentation.
- `inst/extdata/`: Trained models and supporting data files.
- `DESCRIPTION`: Package metadata.
- `NAMESPACE`: Exported functions.
