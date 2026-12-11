#' @import randomForest
# Internal helper: load a saved model
.load_metabric_model <- function(model_file) {

  # Locate model in the installed package
  model_path <- system.file(
    "extdata",
    model_file,
    package = "METABRICPredictor"
  )

  # Support testing in the package development directory
  if (model_path == "") {
    model_path <- file.path("inst", "extdata", model_file)
  }

  if (!file.exists(model_path)) {
    stop("Cannot find model file: ", model_file)
  }

  readRDS(model_path)
}


# Internal helper: prepare input data
.prepare_metabric_data <- function(new_data, model) {

  if (!is.data.frame(new_data)) {
    stop("new_data must be a data.frame.")
  }

  required_features <- names(model$forest$ncat)

  # Check required columns
  missing_features <- setdiff(required_features, names(new_data))

  if (length(missing_features) > 0) {
    stop(
      "Missing required features: ",
      paste(missing_features, collapse = ", ")
    )
  }

  # Select features in the correct order
  prepared_data <- new_data[, required_features, drop = FALSE]

  # Identify categorical features from the trained model
  factor_features <- names(
    model$forest$ncat[model$forest$ncat > 1]
  )

  # Restore the factor levels used during model training
  for (feature in factor_features) {

    values <- as.character(prepared_data[[feature]])
    allowed_levels <- model$forest$xlevels[[feature]]

    unknown_levels <- setdiff(
      unique(values[!is.na(values)]),
      allowed_levels
    )

    if (length(unknown_levels) > 0) {
      stop(
        "Unknown category in ", feature, ": ",
        paste(unknown_levels, collapse = ", ")
      )
    }

    prepared_data[[feature]] <- factor(
      values,
      levels = allowed_levels
    )
  }

  # Check numeric features
  numeric_features <- setdiff(
    required_features,
    factor_features
  )

  for (feature in numeric_features) {
    if (!is.numeric(prepared_data[[feature]])) {
      stop(feature, " must be numeric.")
    }
  }

  # Check missing values
  if (anyNA(prepared_data)) {
    stop(
      "new_data contains missing values. ",
      "Please preprocess the data before prediction."
    )
  }

  prepared_data
}


# Internal helper: perform prediction
.predict_metabric <- function(new_data, model_file) {

  model <- .load_metabric_model(model_file)

  prepared_data <- .prepare_metabric_data(
    new_data,
    model
  )

  votes <- stats::predict(
    model,
    newdata = prepared_data,
    type = "vote"
  )

  # Use a deterministic rule to resolve ties
  predictions <- ifelse(
    votes[, "Negative"] >= votes[, "Positive"],
    "Negative",
    "Positive"
  )

  as.character(predictions)
}


#' Predict Five-Year Breast Cancer Survival Using the Baseline Model
#'
#' Predicts five-year overall survival status using clinical and
#' gene expression features.
#'
#' @param new_data A data frame containing the 18 required baseline
#'   predictor features.
#'
#' @return A character vector containing predicted survival classes:
#'   "Negative" or "Positive".
#'
#' @examples
#' # predictions <- predict_baseline(test_data)
#'
#' @export
predict_baseline <- function(new_data) {

  .predict_metabric(
    new_data,
    "baseline_model.rds"
  )
}


#' Predict Five-Year Breast Cancer Survival Using the Treatment Model
#'
#' Predicts five-year overall survival status using clinical,
#' gene expression and treatment features.
#'
#' @param new_data A data frame containing the 22 required predictor
#'   features, including four treatment variables.
#'
#' @return A character vector containing predicted survival classes:
#'   "Negative" or "Positive".
#'
#' @examples
#' # predictions <- predict_treatment(test_data)
#'
#' @export
predict_treatment <- function(new_data) {

  .predict_metabric(
    new_data,
    "treatment_model.rds"
  )
}
