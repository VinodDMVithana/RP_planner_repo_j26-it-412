"""
Hierarchical Multi-Output Random Forest Model Trainer
Trains on exact dataset categorical values across all features including Back_Preference.
"""

import glob
import os
import joblib
import numpy as np
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split
from sklearn.multioutput import MultiOutputClassifier
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder

# 1. Locate and Load Dataset
excel_candidates = glob.glob('*.xlsx') + glob.glob('../*.xlsx')
if not excel_candidates:
  raise FileNotFoundError('Could not locate dataset (.xlsx) file!')

excel_file = excel_candidates[0]
xls = pd.ExcelFile(excel_file)
sheet_scen = [
    s
    for s in xls.sheet_names
    if 'scen' in s.lower() or '1000' in s.lower()
][0]
sheet_cat = [s for s in xls.sheet_names if 'cat' in s.lower()][0]

df_scen = pd.read_excel(excel_file, sheet_name=sheet_scen)
df_cat = pd.read_excel(excel_file, sheet_name=sheet_cat)

# 2. Map IDs to Categories for Hierarchical Training
cat_map = dict(zip(df_cat['Hairstyle_ID'], df_cat['Category']))
target_cols = [
    'Recommendation1',
    'Recommendation2',
    'Recommendation3',
    'Recommendation4',
]
cat_targets = [f'{col}_Cat' for col in target_cols]

for col in target_cols:
  df_scen[f'{col}_Cat'] = df_scen[col].map(cat_map)

# Exact feature columns from dataset
feature_cols = [
    'Face_shape',
    'Face_Ratio',
    'Forehead_Width',
    'Ears_Prominence',
    'Hair_Type',
    'Hair_Length',
    'Hair_Thickness',
    'Dress_Code',
    'Dress_Type',
    'Dress_Subtype',
    'Dress_Neckline',
    'Age_Category',
    'User_Preferences',
    'Back_Preference',
]

X = df_scen[feature_cols]
Y = df_scen[cat_targets]

# 3. 80/20 Train-Test Split (800 Train / 200 Test)
X_train, X_test, Y_train, Y_test = train_test_split(
    X, Y, test_size=0.20, random_state=42
)

# 4. Pipeline Construction
preprocessor = ColumnTransformer(
    transformers=[
        (
            'cat',
            OneHotEncoder(handle_unknown='ignore', sparse_output=False),
            feature_cols,
        )
    ]
)

classifier = MultiOutputClassifier(
    RandomForestClassifier(
        n_estimators=100,
        max_depth=16,
        min_samples_leaf=1,
        random_state=42,
        n_jobs=-1,
    )
)

pipeline = Pipeline(
    steps=[('preprocessor', preprocessor), ('classifier', classifier)]
)

print('--> Training Hierarchical Model with exact dataset categories...')
pipeline.fit(X_train, Y_train)

# 5. Validation on 200 Hold-out Scenarios
Y_pred = pipeline.predict(X_test)
accs = [
    accuracy_score(Y_test[col], Y_pred[:, i])
    for i, col in enumerate(cat_targets)
]
subset_acc = np.mean(np.all(Y_test.values == Y_pred, axis=1)) * 100
mean_acc = sum(accs) / len(accs) * 100

print('\n' + '=' * 60)
print('          HIERARCHICAL MODEL VALIDATION RESULTS            ')
print('=' * 60)
for idx, col in enumerate(target_cols):
  print(f'{col:<25} Accuracy: {accs[idx]*100:.2f}%')
print('-' * 60)
print(f'Overall Mean Model Accuracy : {mean_acc:.2f}%')
print(f'Exact Match (All 4 slots correct simultaneously): {subset_acc:.2f}%')
print('=' * 60 + '\n')

# 6. Save Model Artifact
model_filename = 'hairstyle_recommender_model.joblib'
joblib.dump(pipeline, model_filename)
print(f'--> Saved trained model to: {model_filename}')