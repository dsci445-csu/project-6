cross_validate_lasso <- function(data) {
  set.seed(42)
  folds <- vfold_cv(data, v = 10, strata = diagnosis)

  lasso_recipe <- recipe(diagnosis ~ sex + age + education + IQ, data = data) |>
    step_impute_median(all_numeric_predictors()) |>
    step_dummy(all_nominal_predictors())

  lasso_spec <- logistic_reg(penalty = tune(), mixture = 1) |>
    set_engine("glmnet") |>
    set_mode("classification")

  lasso_workflow <- workflow() |>
    add_recipe(lasso_recipe) |>
    add_model(lasso_spec)

  penalties <- tibble(penalty = 10^seq(-4, -1, length.out = 10))
  predictions <- vector("list", length(folds$splits))
  selected_penalties <- numeric(length(folds$splits))

  for (i in seq_along(folds$splits)) {
    training_data <- analysis(folds$splits[[i]])
    test_data <- assessment(folds$splits[[i]])
    inner_folds <- vfold_cv(training_data, v = 10, strata = diagnosis)

    tuning <- tune_grid(lasso_workflow, resamples = inner_folds, grid = penalties,
                        metrics = metric_set(roc_auc))
    tuning_metrics <- collect_metrics(tuning)
    if (nrow(tuning_metrics) != nrow(penalties) || any(tuning_metrics$n != 10)) {
      print(collect_notes(tuning))
      stop("Penalty tuning did not complete all folds.")
    }

    best_penalty <- select_best(tuning, metric = "roc_auc")
    selected_penalties[i] <- best_penalty$penalty
    fitted <- finalize_workflow(lasso_workflow, best_penalty) |>
      fit(data = training_data)
    predictions[[i]] <- augment(fitted, new_data = test_data) |>
      mutate(id = folds$id[i])
  }

  predictions <- bind_rows(predictions)
  fold_metrics <- predictions |>
    group_by(id) |>
    metric_set(accuracy, roc_auc, sens, spec)(
      truth = diagnosis, estimate = .pred_class, .pred_case
    ) |>
    ungroup()
  metrics <- fold_metrics |>
    group_by(.metric) |>
    summarise(mean = mean(.estimate), n = n(), .groups = "drop")

  if (nrow(predictions) != nrow(data) || nrow(metrics) != 4 ||
      any(metrics$n != 10) || anyNA(metrics$mean)) {
    stop("Outer cross-validation did not complete all folds.")
  }

  list(predictions = predictions, metrics = metrics,
       penalties = tibble(fold = folds$id, penalty = selected_penalties))
}
