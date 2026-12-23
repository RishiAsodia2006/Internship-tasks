# Real Estate Customer Churn Prediction

## Problem Statement

Customer retention plays an important role in the growth of a real estate agency. Losing existing customers can result in reduced revenue and weakened business relationships.
The objective of this project is to develop a Machine Learning-based Customer Churn Prediction System that identifies customers who are likely to discontinue their relationship with a real estate agency.
Using historical customer data, the system aims to identify churn patterns, understand customer behaviour, and help the agency take proactive steps to improve customer retention.

## Solution

A supervised machine learning approach is used to solve this binary classification problem.
The project follows these steps:
1. **Data Understanding:** Examine the dataset, identify relevant features, and understand the target variable.
2. **Data Cleaning:** Remove duplicate records and handle missing values and inconsistent data.
3. **Exploratory Data Analysis:** Analyse customer behaviour and identify patterns associated with churn.
4. **Data Preprocessing:** Handle numerical and categorical features using imputation, encoding, and feature scaling.
5. **Model Development:** Implement a K-Nearest Neighbors (KNN) Classifier to predict customer churn.
6. **Model Evaluation:** Evaluate predictions using Accuracy, Precision, Recall, F1-score, and a Confusion Matrix.
7. **Model Optimization:** Compare different K values to identify a suitable model configuration.

## Deliverables

### 1. Classification Model

A K-Nearest Neighbors (KNN) Classifier is developed to predict whether a customer will stay with or leave the agency.
- `0` – Customer stays.
- `1` – Customer churns.
The model uses customer demographics, property information, payment behaviour, service interactions, and satisfaction data.

### Model Evaluation

Current validation results for K = 5:
| Metric | Score |
|---|---:|
| Accuracy | 68% |
| Precision | 55% |
| Recall | 34% |
| F1-score | 42% |
Different K values were also tested. K = 7 achieved the highest F1-score (43.94%) among the tested configurations.

### 2. Feature Importance and Churn Analysis

Exploratory Data Analysis identified several customer attributes associated with higher churn:
- **Customer Complaints:** Customers who churned had a higher average number of complaints.
- **Resolution Time:** Churned customers experienced longer average complaint-resolution times.
- **Customer Satisfaction:** Customers who churned reported lower satisfaction scores.
- **Late Payments:** Churned customers had a higher average number of late payments.
- **Customer Engagement:** Customers who churned had more days since their last contact with the agency.
- **Service Plan:** Basic plan customers showed a higher churn rate (40.47%) compared with Standard (32.09%) and Premium (19.33%) customers.
These are preliminary EDA-based indicators, not formal model-derived feature importance scores. Permutation Importance can be added for a model-based feature importance assessment.

### 3. Customer Retention Actions

Based on the analysis, the agency should consider the following actions:
1. **Improve Customer Support:** Prioritize customers with repeated complaints and reduce issue-resolution times.
2. **Strengthen Customer Engagement:** Regularly follow up with inactive customers and maintain consistent communication.
3. **Improve Payment Experience:** Introduce timely payment reminders and flexible payment options for customers with repeated late payments.
4. **Review Basic Plans:** Evaluate the pricing, services, and benefits offered under the Basic plan to improve customer satisfaction.
5. **Personalized Retention:** Identify dissatisfied customers and offer solutions based on their individual concerns.
6. **Monitor Customer Satisfaction:** Collect regular feedback and address service-related concerns before customers decide to leave.
7. **Track Retention Performance:** Monitor churn rates and evaluate whether retention strategies are improving customer retention.

## Conclusion

The agency should adopt a proactive, data-driven approach rather than waiting for customers to discontinue their services.
By identifying dissatisfied customers, improving complaint resolution, strengthening customer relationships, and reviewing service quality, the agency can take targeted steps to reduce customer churn.
The prediction model can support these decisions by highlighting potential churn risks. However, its current recall of 34% indicates that further improvement is necessary before relying on it for actual retention decisions.
Ultimately, combining machine learning predictions with better customer support and targeted retention strategies can help the agency build stronger customer relationships and improve long-term retention.

## Technologies Used

- Python
- Pandas
- NumPy
- Matplotlib
- Seaborn
- Scikit-learn
- Jupyter Notebook