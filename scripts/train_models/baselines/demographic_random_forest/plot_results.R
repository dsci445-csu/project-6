rf_results <- tibble(
  disorder = c("Adjustment", "Alcohol use", 
               "Bipolar", "PTSD", "Schizophrenia"),
  auc = c(0.9089, 0.8660, 0.8633, 0.9490, 0.9429)
)

ggplot(rf_results, aes(x = disorder, y = auc)) +
  geom_col(fill = "steelblue") +
  geom_text(aes(label = round(auc, 3)), vjust = -0.5) +
  ylim(0, 1) +
  labs(
    title = "Demographic Random Forest Performance",
    x = "Psychiatric Disorder",
    y = "Mean ROC AUC"
  ) +
  theme_minimal()

library(tidymodels)

comparison <- tibble(
  comparison = c("Adjustment disorder",
                 "Alcohol use disorder",
                 "Bipolar disorder",
                 "PTSD",
                 "Schizophrenia"),
  `Demographic random forest` = c(0.9088889,
                                  0.8659506,
                                  0.8633069,
                                  0.9490000,
                                  0.9429209),
  `Paper (EEG + demographics)` = c(0.9375,
                                   0.9321,
                                   0.9213,
                                   0.9538,
                                   0.9383)
) |>
  pivot_longer(-comparison, names_to = "model", values_to = "auc")


plot <- ggplot(comparison, aes(auc, comparison, fill = model)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(label = scales::percent(auc, accuracy = 0.1)),
    position = position_dodge(width = 0.9),
    hjust = -0.1,
    size = 3.5
  ) +
  scale_x_continuous(limits = c(0, 1), labels = scales::label_percent()) +
  labs(title = "Cross-validated AUC: random forest vs paper",
       x = "AUC", y = NULL, fill = NULL) +
  theme_minimal()

sens_spec <- tibble(
  disorder = c("Adjustment disorder",
               "Alcohol use disorder",
               "Bipolar disorder",
               "PTSD",
               "Schizophrenia"),
  Sensitivity = c(0.7750000,
                  0.7388889,
                  0.7404762,
                  0.8066667,
                  0.8795455),
  Specificity = c(0.9244444,
                  0.8633333,
                  0.8633333,
                  0.9377778,
                  0.8822222)
) |>
  pivot_longer(-disorder, names_to = "metric", values_to = "value")

sens_spec_plot <- ggplot(sens_spec, aes(value, disorder, fill = metric)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(label = scales::percent(value, accuracy = 0.1)),
    position = position_dodge(width = 0.9),
    hjust = -0.1,
    size = 3.5
  ) +
  scale_x_continuous(
    limits = c(0, 1.08),
    breaks = seq(0, 1, 0.25),
    labels = scales::label_percent()
  ) +
  labs(
    title = "Random Forest: Sensitivity vs Specificity",
    x = "Percentage",
    y = NULL,
    fill = NULL
  ) +
  theme_minimal()

sens_spec_plot

