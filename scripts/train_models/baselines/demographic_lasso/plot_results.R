library(tidymodels)

files <- c("adjustment.csv", "alcohol_use.csv", "bipolar.csv", "ptsd.csv", "schizophrenia.csv")
matrices <- bind_rows(lapply(file.path("results", "demographic_lasso", files), read.csv))

plot <- ggplot(matrices, aes(predicted, actual, fill = n)) +
  geom_tile(color = "white") +
  geom_text(aes(label = n)) +
  facet_wrap(~comparison) +
  scale_fill_gradient(low = "white", high = "steelblue") +
  labs(title = "Lasso: cross-validated confusion matrices",
       x = "Predicted", y = "Actual", fill = "Count") +
  theme_minimal()

ggsave("results\\demographic_lasso\\lasso_confusion_matrices.png", plot, width = 10, height = 7)

comparison <- matrices |>
  distinct(comparison, auc) |>
  rename(`Demographic lasso` = auc) |>
  mutate(`Paper (EEG + demographics)` = c(0.9375, 0.9321, 0.9213, 0.9538, 0.9383)) |>
  pivot_longer(-comparison, names_to = "model", values_to = "auc")

plot <- ggplot(comparison, aes(auc, comparison, fill = model)) +
  geom_col(position = "dodge") +
  scale_x_continuous(limits = c(0, 1), labels = scales::label_percent()) +
  labs(title = "Cross-validated AUC: Lasso vs paper",
       subtitle = "Nested cross-validation; different predictors and splits",
       x = "AUC", y = NULL, fill = NULL) +
  theme_minimal()

ggsave("results\\demographic_lasso\\lasso_paper_auc_comparison.png", plot, width = 10, height = 5)
