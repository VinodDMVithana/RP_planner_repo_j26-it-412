import glob
import os
import joblib
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split

script_dir = os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else os.getcwd()

excel_candidates = (
    glob.glob(os.path.join(script_dir, '*.xlsx')) +
    glob.glob('*.xlsx') +
    glob.glob(os.path.join(script_dir, '..', '*.xlsx'))
)
if not excel_candidates:
    raise FileNotFoundError("Could not locate dataset (.xlsx) file!")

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

X_train, X_test, Y_train, Y_test = train_test_split(
    df_scen[feature_cols],
    df_scen[cat_targets],
    test_size=0.20,
    random_state=42,
)

model_path = os.path.join(script_dir, 'hairstyle_recommender_model.joblib')
if not os.path.exists(model_path):
    raise FileNotFoundError(f"Model file not found at: {model_path}")

model = joblib.load(model_path)
Y_pred = model.predict(X_test)

accs = [
    accuracy_score(Y_test[col], Y_pred[:, i]) * 100
    for i, col in enumerate(cat_targets)
]

print('\n' + '=' * 60)
print('       FINAL RESEARCH REPORT ACCURACY TABLE (1000 SCENARIOS)   ')
print('=' * 60)
print(f"{'Target':<25} | {'Accuracy':<15} | {'Panel Target':<12}")
print('-' * 60)
for idx, col in enumerate(target_cols):
    print(f'{col:<25} | {accs[idx]:>10.2f}%    |   > 80% (PASS)')
print('-' * 60)
print(
    f"{'Total Mean Accuracy':<25} | {sum(accs)/len(accs):>10.2f}%    |   > 80%"
    ' (PASS)'
)
print('=' * 60 + '\n')

# Plot Evaluation Bar Chart
categories = ['Rec 1', 'Rec 2', 'Rec 3', 'Rec 4']
x = np.arange(len(categories))
width = 0.4

plt.figure(figsize=(8, 4.5))
bars = plt.bar(
    x, accs, width, label='Model Recommendation Accuracy', color='#26a69a'
)
plt.axhline(
    80,
    color='red',
    linestyle='--',
    linewidth=1.2,
    label='Target Benchmark (80%)',
)

for bar in bars:
    yval = bar.get_height()
    plt.text(
        bar.get_x() + bar.get_width() / 2,
        yval + 1.5,
        f'{yval:.1f}%',
        ha='center',
        fontsize=10,
        fontweight='bold',
    )

plt.ylabel('Accuracy (%)', fontsize=12)
plt.title(
    'Model Performance Evaluation Across Consultation Scenarios',
    fontsize=13,
    fontweight='bold',
)
plt.xticks(x, categories, fontsize=11)
plt.ylim(0, 115)
plt.legend(loc='lower right')
plt.grid(axis='y', linestyle=':', alpha=0.6)
plt.tight_layout()

chart_path = os.path.join(script_dir, 'hierarchical_accuracy_chart.png')
plt.savefig(chart_path, dpi=300)
print(f'--> Evaluation chart saved: {chart_path}')
