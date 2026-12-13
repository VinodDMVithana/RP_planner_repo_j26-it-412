import os
import glob
import pandas as pd
import openpyxl

# 1. Target the exact file or auto-detect
excel_file = 'Hairstyle_Recommendation_1000_Stratified_Mixed.xlsx'
if not os.path.exists(excel_file):
    found = glob.glob('*.xlsx')
    if found:
        excel_file = found[0]
    else:
        raise FileNotFoundError('No .xlsx file found in this folder!')

print(f'--> Loading: {excel_file}')
xls = pd.ExcelFile(excel_file)

sheet_scen = [s for s in xls.sheet_names if 'scen' in s.lower() or '1000' in s.lower()][0]
sheet_cat = [s for s in xls.sheet_names if 'cat' in s.lower()][0]

df_scen = pd.read_excel(excel_file, sheet_name=sheet_scen)
df_cat = pd.read_excel(excel_file, sheet_name=sheet_cat)

# 2. Length Feasibility Hierarchy
LENGTH_HIERARCHY = {
    'Shortest - Gents Type': 0,
    'Ear Length': 1,
    'Shoulder Length': 2,
    'Back Length': 3,
    'Between Back and Waist': 4,
    'Waist Length': 5,
    'More Than Back Length': 6,
    'Butt Length': 7,
}

# 3. Robust Cosmetology Scoring with Graduated Feasibility
def calculate_score(scenario, hairstyle):
    u_len = LENGTH_HIERARCHY.get(str(scenario['Hair_Length']).strip(), 2)
    min_len = LENGTH_HIERARCHY.get(str(hairstyle['Min_Hair_Length']).strip(), 0)

    # Length Feasibility Constraint
    if u_len < min_len:
        diff = min_len - u_len
        # Heavy penalty per step difference (severely downranks distant lengths)
        score = -100.0 * diff
    else:
        score = 15.0  # Feasibility bonus

    # Dimension 1: Face Shape Balance (35 pts)
    comp_faces = str(hairstyle['Compatible_Face_Shapes'])
    u_face = str(scenario['Face_shape']).strip()
    if u_face in comp_faces:
        score += 35.0
    elif 'Oval' in comp_faces:
        score += 20.0
    else:
        score += 10.0

    # Dimension 2: Attire Silhouette Harmony (25 pts)
    best_attire = str(hairstyle['Best_Dress_Types'])
    u_attire = str(scenario['Dress_Type']).strip()
    if u_attire in best_attire:
        score += 25.0
    elif 'Dress' in best_attire or 'All' in best_attire:
        score += 15.0
    else:
        score += 5.0

    # Dimension 3: Neckline Alignment (25 pts)
    best_neck = str(hairstyle['Best_Necklines'])
    u_neck = str(scenario['Dress_Neckline']).strip()
    if u_neck in best_neck:
        score += 25.0
    elif 'All' in best_neck:
        score += 15.0
    else:
        score += 8.0

    # Dimension 4: Hair Texture Compatibility (15 pts)
    comp_types = str(hairstyle['Compatible_Hair_Types'])
    u_type = str(scenario['Hair_Type']).strip()
    if u_type in comp_types:
        score += 15.0
    elif 'Wavy' in comp_types or 'All' in comp_types:
        score += 10.0
    else:
        score += 5.0

    return score

# 4. Recommendation Logic with Zero Duplicates and Strict Fallback
rec1_col, rec2_col, rec3_col, rec4_col = [], [], [], []

for _, scen in df_scen.iterrows():
    assigned = []

    # --- Recommendation 1: Best from Expert_Category_Choice_1 ---
    cat1 = scen['Expert_Category_Choice_1']
    pool1 = df_cat[df_cat['Category'] == cat1]
    scores1 = [(row['Hairstyle_ID'], calculate_score(scen, row)) for _, row in pool1.iterrows()]
    scores1.sort(key=lambda x: x[1], reverse=True)
    r1 = scores1[0][0]
    assigned.append(r1)

    # --- Recommendation 2: Best from Expert_Category_Choice_2 (Excluding r1) ---
    cat2 = scen['Expert_Category_Choice_2']
    pool2 = df_cat[df_cat['Category'] == cat2]
    scores2 = [
        (row['Hairstyle_ID'], calculate_score(scen, row))
        for _, row in pool2.iterrows()
        if row['Hairstyle_ID'] not in assigned
    ]
    scores2.sort(key=lambda x: x[1], reverse=True)
    r2 = scores2[0][0]
    assigned.append(r2)

    # --- Recommendations 3 & 4: User Preference with Feasibility Fallback ---
    u_pref = scen['User_Preferences']

    if str(u_pref).strip() in ['No Preference / Any', 'Any', 'None']:
        all_scores = [
            (row['Hairstyle_ID'], calculate_score(scen, row))
            for _, row in df_cat.iterrows()
            if row['Hairstyle_ID'] not in assigned
        ]
        all_scores.sort(key=lambda x: x[1], reverse=True)
        r3 = all_scores[0][0]
        assigned.append(r3)
        r4 = all_scores[1][0]
        assigned.append(r4)
    else:
        pool_pref = df_cat[df_cat['Category'] == u_pref]
        scores_pref = [
            (row['Hairstyle_ID'], calculate_score(scen, row))
            for _, row in pool_pref.iterrows()
            if row['Hairstyle_ID'] not in assigned
        ]
        scores_pref.sort(key=lambda x: x[1], reverse=True)

        # Check if the preferred category has styles that are physically feasible (score > 0)
        feasible_pref = [item for item in scores_pref if item[1] > 0]

        if len(feasible_pref) >= 2:
            r3 = feasible_pref[0][0]
            assigned.append(r3)
            r4 = feasible_pref[1][0]
            assigned.append(r4)
        elif len(feasible_pref) == 1:
            r3 = feasible_pref[0][0]
            assigned.append(r3)
            # Fallback for r4 to top overall feasible style
            rem = [
                (row['Hairstyle_ID'], calculate_score(scen, row))
                for _, row in df_cat.iterrows()
                if row['Hairstyle_ID'] not in assigned
            ]
            rem.sort(key=lambda x: x[1], reverse=True)
            r4 = rem[0][0]
            assigned.append(r4)
        else:
            # Entire category is physically infeasible; fallback to top overall feasible styles
            rem = [
                (row['Hairstyle_ID'], calculate_score(scen, row))
                for _, row in df_cat.iterrows()
                if row['Hairstyle_ID'] not in assigned
            ]
            rem.sort(key=lambda x: x[1], reverse=True)
            r3 = rem[0][0]
            assigned.append(r3)
            r4 = rem[1][0]
            assigned.append(r4)

    rec1_col.append(r1)
    rec2_col.append(r2)
    rec3_col.append(r3)
    rec4_col.append(r4)

# 5. Overwrite the Excel cleanly
df_scen['Recommendation1'] = rec1_col
df_scen['Recommendation2'] = rec2_col
df_scen['Recommendation3'] = rec3_col
df_scen['Recommendation4'] = rec4_col

with pd.ExcelWriter(excel_file, engine='openpyxl', mode='a', if_sheet_exists='replace') as writer:
    df_scen.to_excel(writer, sheet_name=sheet_scen, index=False)

print('SUCCESS: Recommendations recalculated with strict physical feasibility!')