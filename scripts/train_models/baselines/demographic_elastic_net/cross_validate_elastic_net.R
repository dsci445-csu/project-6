cross_validate_elastic_net <- function(data) {
  set.seed(42)
  folds <-vfold_cv(data, v = 10, strata = diagnosis)
  
  en_recipe <- recipe(diagnosis ~ sex + age + education + IQ,
                      data = data) |>
    step_impute_median(all_numeric_predictors()) |>
    step_dummy(all_nominal_predictors()) 
  
  en_spec <- logistic_reg(penalty = tune(), mixture = tune()) |>
    set_engine("glmnet") |>
    set_mode("classification")
  
  en_workflow <- workflow() |>
    add_recipe(en_recipe) |>
    add_model(en_spec)
  
  grid <- tidyr:: crossing(
    penalty = 10^seq(-4, 0, length.out = 15),
    mixture = c(0, 0.25, 0.5, 0.75, 1)
  )
  
  predictions <- vector("list", length(folds$splits))
  selected_penalties <- numeric(length(folds$splits))
  selected_mixtures <- numeric(length(folds$splits))
  
  for (i in seq_along(folds$splits)) {
    training_data <- analysis(folds$splits[[i]])
    test_data <- assessment(folds$splits[[i]])
    
    inner_folds <- vfold_cv(training_data, v = 10, strata = diagnosis)
    
    tuning <- tune_grid(
      en_workflow,
      resamples = inner_folds,
      grid = grid,
      metrics = metric_set(roc_auc)
    )
    
    best <- select_best(tuning, metric = "roc_auc")
    
    selected_penalties[i] <- best$penalty
    selected_mixtures[i] <- best$mixture
    
    fitted <- finalize_workflow(en_workflow, best) |>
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
  
  list(
    predictions = predictions,
    metrics = metrics,
    parameters = tibble(
      fold = folds$id,
      penalty = selected_penalties,
      mixture = selected_mixtures
    )
  )
}
