# Predicting Psychiatric Disorders Using Demographic Data

**DSCI 445 - Group 6**
Colorado State University

## Project Overview

The purpose of this project is to investigate how accurately
machine learning models can classify psychiatric disorders
using demographic information alone. Our project builds upon the
research conducted by Park et al. (2021), which used
electroencephalography (EEG) and demographic data to classify
psychiatric disorders.

Our primary objective is to establish demographic-only
baseline models and compare their performance to the results
reported in the original study. We also explore the
effectiveness of multiclass classification.

## Contributors
- Nathaniel Enis
- Sean Jenkins
- Jakob Markusfeld

## Dataset

The dataset contains demographic information, EEG measurements,
and psychiatric diagnoses from 945 individuals.

For our demographic-only models, we use the following predictors:

- Age
- Sex
- Education
- IQ

Our binary classification models compare healthy controls
against each of the following psychiatric disorders:

- Adjustment disorder
- Alcohol use disorder
- Bipolar disorder
- Post-traumatic stress disorder (PTSD)
- Schizophrenia

## Machine Learning Methods

The following machine learning methods were implemented:

### Binary Classification

- Logistic Regression
- Random Forest
- Elastic Net

### Multiclass Classification

- K-Nearest Neighbors (KNN)
- Linear Discriminant Analysis (LDA)

The binary classification models were evaluated using
10-fold stratified cross-validation.

Model performance was evaluated using accuracy, ROC AUC,
sensitivity, specificity, and confusion matrices.

## Repository Structure

- `datasets/`: Contains the original, demographic-only,
training, and testing datasets.
- `scripts/data_preprocessing/`: Contains scripts used to
prepare the datasets and generate descriptive statistics.
- `scripts/train-models/`: Contains the scripts used to train 
and evaluate the machine learning models.
- `results/`: Contains model performance matrices, confusion
matrices, and comparison figures.
- `deliverables/`: Contains the final paper and supporting figures

## Installation and Dependencies

This project primarily uses R and R Markdown. Python was
used for data preprocessing.

The following R packages can be installed using :

```r
install.packages(c(
  "tidymodels",
  "here",
  "randomForest",
  "glmnet",
  "kknn",
  "discrim",
  "MASS",
  "yardstick",
  "scales",
  "rmarkdown",
  "knitr"
))
```

To reproduce the Python data preprocessing steps, install:

```bash
pip install pandas scikit-learn
```

## Reproducing the Results

1. Clone or download this repository.
2. Open the repository in RStudio.
3. Set the working directory to the root of the repository.
4. Install the required packages listed above.
5. Run the desired model scripts located in `scripts/train_models/baselines/`.
6. Run the corresponding plotting scripts to recreate the model comparison figures.
7. Model results can be found in the `results/` directory.

The processed datasets are already included in the repository.
Therefore, Python preprocessing is not required to reproduce
the models.

## Results

The following table summarizes the ROC AUC values obtained
from our demographic-only binary classification models.

| Disorder | Logistic Regression | Random Forest | Elastic Net |
|---|---:|---:|---:|
| Adjustment | 0.960 | 0.909 | 0.949 |
| Alcohol Use | 0.882 | 0.866 | 0.884 |
| Bipolar | 0.811 | 0.863 | 0.800 |
| PTSD | 0.928 | 0.949 | 0.934 |
| Schizophrenia | 0.913 | 0.949 | 0.913 |
| Mean AUC | 0.899 | 0.906 | 0.896 |

Our results suggest that demographic information alone can
provide substantial predictive ability when classifying
individual psychiatric disorders against healthy controls.

Random forest achieved the highest average ROC AUC among our
binary classification models. These findings highlight
the importance of establishing demographic-only baselines
when evaluating the additional predictive value of EEG data.

## Limitations

- Limited sample sizes for certain psychiatric disorders.
- Imbalanced classes across psychiatric disorders.
- Limited generalizability to other populations.
- Lack of independent external validation.

This project is intended for academic research and is not
intended for clinical diagnosis.

## Final Paper

The final paper, including detailed methodology, results, 
and discussion, can be found here:

[Final Paper](deliverables/final_paper.pdf)

The R Markdown source is located at
`deliverables/final_paper.rmd`.

## References

Park et al. (2021). Identification of Major Psychiatric
Disorders From Resting-State Electroencephalography Using
a Machine Learning Approach.

## License

This project is licensed under the GNU General Public
License v3.0. See the [LICENSE](LICENSE) file for details.
