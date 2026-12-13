"""
Hairstyle Recommendation Engine
Cosmetology Knowledge-Based System for South Asian Bridal & Event Styling
"""

import os
import glob
import pandas as pd

CURRENT_DIR = os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else os.getcwd()


# ---------------------------------------------------------
# 1. CATALOG INITIALIZATION & DATA LOADING
# ---------------------------------------------------------
def _load_hairstyle_catalog() -> pd.DataFrame:
    """
    Locates and loads the Hairstyle_Catalog sheet from the master Excel workbook.
    """
    candidates = (
        glob.glob(os.path.join(CURRENT_DIR, '*.xlsx')) +
        glob.glob('*.xlsx') +
        glob.glob(os.path.join(CURRENT_DIR, '..', '*.xlsx'))
    )
    
    # Filter for hairstyle master files
    dataset_files = [f for f in candidates if 'stratified' in f.lower() or 'hairstyle' in f.lower()]
    
    if not dataset_files:
        raise FileNotFoundError(f"Could not locate the hairstyle database (.xlsx) in {CURRENT_DIR}")
        
    excel_path = dataset_files[0]
    xls = pd.ExcelFile(excel_path)
    
    # Match the catalog sheet dynamically
    cat_sheets = [s for s in xls.sheet_names if 'cat' in s.lower()]
    if not cat_sheets:
        raise ValueError(f"No catalog sheet found in {excel_path}. Available sheets: {xls.sheet_names}")
        
    catalog_df = pd.read_excel(excel_path, sheet_name=cat_sheets[0])
    return catalog_df


CATALOG_DF = _load_hairstyle_catalog()

# Hair length ordinal rank for physical feasibility check
LENGTH_HIERARCHY = {
    'Shortest - Gents Type': 0,
    'Ear Length': 1,
    'Shoulder Length': 2,
    'Back Length': 3,
    'Between Back and Waist': 4,
    'Waist Length': 5,
    'More Than Back Length': 6,
    'Butt Length': 7
}


# ---------------------------------------------------------
# 2. COSMETOLOGY SCORING FUNCTION
# ---------------------------------------------------------
def calculate_cosmetology_score(user_profile: dict, hairstyle_row) -> float:
    """
    Computes cosmetology harmony score across key facial, physical, and attire dimensions:
    1. Feasibility Constraint (Hair length volume threshold)
    2. Facial Geometric Harmony (Face shape + proportion + forehead width) (35 pts)
    3. Attire Silhouette Complement (25 pts)
    4. Neckline Alignment (25 pts)
    5. Hair Texture & Density Compatibility (15 pts)
    6. Client Back Coverage Preference (10 pts)
    """
    user_len = LENGTH_HIERARCHY.get(str(user_profile.get('Hair_Length', '')).strip(), 2)
    min_len = LENGTH_HIERARCHY.get(str(hairstyle_row['Min_Hair_Length']).strip(), 0)

    # 1. Graduated Length Feasibility
    if user_len < min_len:
        diff = min_len - user_len
        # Down rank exponentially per step difference so impossible lengths are excluded
        score = -100.0 * diff
    else:
        score = 15.0  # Feasibility bonus

    # 2. Dimension 1: Face Shape & Facial Harmony (35 pts)
    comp_faces = str(hairstyle_row['Compatible_Face_Shapes'])
    user_face = str(user_profile.get('Face_shape', '')).strip()
    if user_face in comp_faces:
        score += 35.0
    elif user_face == 'Oval':
        score += 25.0  # Oval faces universally harmonize with almost all hairstyles
    elif 'Oval' in comp_faces:
        score += 15.0  # Hairstyle has wide aesthetic adaptability
    else:
        score += 10.0

    # Forehead width harmony bonus (balances upper third proportion)
    forehead = str(user_profile.get('Forehead_Width', '')).strip()
    desc = str(hairstyle_row.get('Description', ''))
    name = str(hairstyle_row.get('Hairstyle_Name', ''))
    if forehead == 'Wide' and any(kw in desc or kw in name for kw in ['Fringe', 'Bangs', 'Side-Swept', 'Volume']):
        score += 5.0
    elif forehead == 'Narrow' and any(kw in desc or kw in name for kw in ['High Bun', 'Crown', 'Sleek']):
        score += 5.0

    # 3. Dimension 2: Attire Silhouette Harmony (25 pts)
    best_attire = str(hairstyle_row['Best_Dress_Types'])
    user_attire = str(user_profile.get('Dress_Type', '')).strip()
    if user_attire in best_attire:
        score += 25.0
    elif 'Dress' in best_attire or 'All' in best_attire:
        score += 15.0
    else:
        score += 5.0

    # 4. Dimension 3: Neckline Alignment (25 pts)
    best_neck = str(hairstyle_row['Best_Necklines'])
    user_neck = str(user_profile.get('Dress_Neckline', '')).strip()
    if user_neck in best_neck:
        score += 25.0
    elif 'All' in best_neck:
        score += 15.0
    else:
        score += 8.0

    # 5. Dimension 4: Hair Texture & Density Compatibility (15 pts)
    comp_types = str(hairstyle_row['Compatible_Hair_Types'])
    user_texture = str(user_profile.get('Hair_Type', '')).strip()
    if user_texture in comp_types:
        score += 15.0
    elif 'Wavy' in comp_types or 'All' in comp_types:
        score += 10.0
    else:
        score += 5.0

    # Hair thickness adaptation bonus
    thickness = str(user_profile.get('Hair_Thickness', '')).strip()
    cat = str(hairstyle_row.get('Category', ''))
    if 'Low' in thickness and 'Bun' in cat:
        score += 3.0  # Structured padded buns assist lower volume hair
    elif 'Max' in thickness and 'Loose' in cat:
        score += 3.0  # High volume hair carries open styles beautifully

    # 6. Dimension 5: Back Coverage Preference (10 pts)
    back_pref = str(user_profile.get('Back_Preference', '')).strip()
    if back_pref == 'Show Back':
        if cat in ['Bun / Updo', 'Ponytail']:
            score += 10.0
    elif back_pref == 'Cover Back':
        if cat in ['Loose / Open Hair', 'Braided Style']:
            score += 10.0
    elif back_pref in ['Neutral', '']:
        score += 5.0

    return score


# ---------------------------------------------------------
# 3. ASSET & PLACEHOLDER RESOLVER
# ---------------------------------------------------------
def _resolve_image_path(relative_path: str) -> str:
    """
    Verifies that the reference image exists locally on disk.
    If missing, routes seamlessly to default_placeholder.jpg.
    """
    default_placeholder = 'assets/hairstyles/default_placeholder.jpg'
    
    if not relative_path or pd.isna(relative_path):
        return default_placeholder

    clean_path = str(relative_path).strip().replace('\\', '/').lstrip('/')
    abs_path = os.path.join(CURRENT_DIR, clean_path)
    
    if os.path.exists(abs_path) or os.path.exists(clean_path):
        return clean_path
    
    return default_placeholder


def _format_recommendation_item(row, rec_type: str, match_score: float) -> dict:
    """Builds the structured dictionary deliverable for UI/API consumption."""
    front_img = row.get('Image_Front_Ref') if 'Image_Front_Ref' in row else row.get('Image_Ref', '')
    return {
        'Hairstyle_ID': row['Hairstyle_ID'],
        'Hairstyle_Name': row['Hairstyle_Name'],
        'Category': row['Category'],
        'Cultural_Archetype': row['Cultural_Archetype'],
        'Min_Hair_Length': row['Min_Hair_Length'],
        'Recommendation_Type': rec_type,
        'Match_Score': round(match_score, 1),
        'Image_Front_Ref': _resolve_image_path(front_img),
        'Description': row['Description'],
    }


# ---------------------------------------------------------
# 4. CORE RECOMMENDATION PIPELINE
# ---------------------------------------------------------
def get_hairstyle_recommendations(user_profile: dict) -> list[dict]:
    """
    Generates 4 unique, feasibility-checked recommendations for any client:
      - Rec 1: Top scoring hairstyle matching Expert_Category_Choice_1
      - Rec 2: Top scoring hairstyle matching Expert_Category_Choice_2
      - Rec 3: Top scoring hairstyle matching User_Preferences (or ML predicted category 3)
      - Rec 4: 2nd best hairstyle matching User_Preferences (or ML predicted category 4)
    """
    expert_cat1 = user_profile.get('Expert_Category_Choice_1')
    expert_cat2 = user_profile.get('Expert_Category_Choice_2')
    user_pref = user_profile.get('User_Preferences', 'No Preference / Any')
    pred_cats = user_profile.get('Predicted_Categories', [])

    # Heuristic category fallback if not provided
    if not expert_cat1:
        attire = str(user_profile.get('Dress_Type', '')).strip()
        expert_cat1 = 'Bun / Updo' if attire in ['Saree', 'Formal'] else 'Half-Updo'
    if not expert_cat2:
        expert_cat2 = 'Loose / Open Hair'

    assigned_ids = set()
    recommendations = []

    # --- Recommendation 1: Best from Expert Category Choice 1 ---
    pool1 = CATALOG_DF[CATALOG_DF['Category'] == expert_cat1]
    scores1 = [
        (row, calculate_cosmetology_score(user_profile, row)) 
        for _, row in pool1.iterrows()
    ]
    scores1.sort(key=lambda x: x[1], reverse=True)
    best_row1, s1 = scores1[0]
    assigned_ids.add(best_row1['Hairstyle_ID'])
    recommendations.append(_format_recommendation_item(best_row1, 'Expert Stylist Recommendation 1', s1))

    # --- Recommendation 2: Best from Expert Category Choice 2 (No Duplicates) ---
    pool2 = CATALOG_DF[CATALOG_DF['Category'] == expert_cat2]
    scores2 = [
        (row, calculate_cosmetology_score(user_profile, row)) 
        for _, row in pool2.iterrows() 
        if row['Hairstyle_ID'] not in assigned_ids
    ]
    scores2.sort(key=lambda x: x[1], reverse=True)
    best_row2, s2 = scores2[0]
    assigned_ids.add(best_row2['Hairstyle_ID'])
    recommendations.append(_format_recommendation_item(best_row2, 'Expert Stylist Recommendation 2', s2))

    # --- Recommendations 3 & 4: User Preference OR ML Predicted Alternative ---
    is_open_pref = str(user_pref).strip() in ['No Preference / Any', 'Any', 'None']

    # If user has no specific preference and ML predicted categories are available, use ML predicted cat 3 & 4
    if is_open_pref and len(pred_cats) >= 4:
        ml_cat3 = pred_cats[2]
        ml_cat4 = pred_cats[3]

        pool3 = CATALOG_DF[(CATALOG_DF['Category'] == ml_cat3) & (~CATALOG_DF['Hairstyle_ID'].isin(assigned_ids))]
        if pool3.empty:
            pool3 = CATALOG_DF[~CATALOG_DF['Hairstyle_ID'].isin(assigned_ids)]
        scores3 = [(row, calculate_cosmetology_score(user_profile, row)) for _, row in pool3.iterrows()]
        scores3.sort(key=lambda x: x[1], reverse=True)
        r3, s3 = scores3[0]
        assigned_ids.add(r3['Hairstyle_ID'])
        recommendations.append(_format_recommendation_item(r3, f'ML Predictive Fit ({ml_cat3})', s3))

        pool4 = CATALOG_DF[(CATALOG_DF['Category'] == ml_cat4) & (~CATALOG_DF['Hairstyle_ID'].isin(assigned_ids))]
        if pool4.empty:
            pool4 = CATALOG_DF[~CATALOG_DF['Hairstyle_ID'].isin(assigned_ids)]
        scores4 = [(row, calculate_cosmetology_score(user_profile, row)) for _, row in pool4.iterrows()]
        scores4.sort(key=lambda x: x[1], reverse=True)
        r4, s4 = scores4[0]
        assigned_ids.add(r4['Hairstyle_ID'])
        recommendations.append(_format_recommendation_item(r4, f'ML Predictive Fit ({ml_cat4})', s4))

    elif is_open_pref:
        remaining = [
            (row, calculate_cosmetology_score(user_profile, row)) 
            for _, row in CATALOG_DF.iterrows() 
            if row['Hairstyle_ID'] not in assigned_ids
        ]
        remaining.sort(key=lambda x: x[1], reverse=True)
        r3, s3 = remaining[0]
        assigned_ids.add(r3['Hairstyle_ID'])
        recommendations.append(_format_recommendation_item(r3, 'Alternative Best Fit', s3))

        r4, s4 = remaining[1]
        assigned_ids.add(r4['Hairstyle_ID'])
        recommendations.append(_format_recommendation_item(r4, 'Alternative Best Fit', s4))
    else:
        pref_pool = CATALOG_DF[CATALOG_DF['Category'] == user_pref]
        pref_scores = [
            (row, calculate_cosmetology_score(user_profile, row)) 
            for _, row in pref_pool.iterrows() 
            if row['Hairstyle_ID'] not in assigned_ids
        ]
        pref_scores.sort(key=lambda x: x[1], reverse=True)

        feasible_pref = [item for item in pref_scores if item[1] > 0]

        if len(feasible_pref) >= 2:
            r3, s3 = feasible_pref[0]
            assigned_ids.add(r3['Hairstyle_ID'])
            recommendations.append(_format_recommendation_item(r3, 'User Preferred Match 1', s3))

            r4, s4 = feasible_pref[1]
            assigned_ids.add(r4['Hairstyle_ID'])
            recommendations.append(_format_recommendation_item(r4, 'User Preferred Match 2', s4))
        elif len(feasible_pref) == 1:
            r3, s3 = feasible_pref[0]
            assigned_ids.add(r3['Hairstyle_ID'])
            recommendations.append(_format_recommendation_item(r3, 'User Preferred Match', s3))

            rem = [
                (row, calculate_cosmetology_score(user_profile, row)) 
                for _, row in CATALOG_DF.iterrows() 
                if row['Hairstyle_ID'] not in assigned_ids
            ]
            rem.sort(key=lambda x: x[1], reverse=True)
            r4, s4 = rem[0]
            assigned_ids.add(r4['Hairstyle_ID'])
            recommendations.append(_format_recommendation_item(r4, 'Alternative Best Fit', s4))
        else:
            rem = [
                (row, calculate_cosmetology_score(user_profile, row)) 
                for _, row in CATALOG_DF.iterrows() 
                if row['Hairstyle_ID'] not in assigned_ids
            ]
            rem.sort(key=lambda x: x[1], reverse=True)
            r3, s3 = rem[0]
            assigned_ids.add(r3['Hairstyle_ID'])
            recommendations.append(_format_recommendation_item(r3, 'Alternative Feasible Fit 1', s3))

            r4, s4 = rem[1]
            assigned_ids.add(r4['Hairstyle_ID'])
            recommendations.append(_format_recommendation_item(r4, 'Alternative Feasible Fit 2', s4))

    return recommendations


# ---------------------------------------------------------
# 5. CLI TEST RUNNER
# ---------------------------------------------------------
if __name__ == '__main__':
    sample_profile = {
        'Face_shape': 'Oval',
        'Hair_Length': 'Waist Length',
        'Hair_Type': 'Wavy',
        'Dress_Type': 'Saree',
        'Dress_Neckline': 'High Closed',
        'Expert_Category_Choice_1': 'Bun / Updo',
        'Expert_Category_Choice_2': 'Braided Style',
        'User_Preferences': 'Half-Updo',
        'Back_Preference': 'Show Back',
        'Forehead_Width': 'Medium',
        'Hair_Thickness': 'Soft Mid Thick'
    }

    print("\n=========================================================")
    print("      HAIRSTYLE RECOMMENDATION ENGINE TEST RUNNER        ")
    print("=========================================================")
    print(f"Profile: {sample_profile['Face_shape']} face | {sample_profile['Hair_Length']} | {sample_profile['Dress_Type']}")
    print("---------------------------------------------------------")

    results = get_hairstyle_recommendations(sample_profile)
    for idx, rec in enumerate(results, 1):
        print(f"\n[{idx}] {rec['Recommendation_Type']}")
        print(f"    Hairstyle ID : {rec['Hairstyle_ID']}")
        print(f"    Name         : {rec['Hairstyle_Name']}")
        print(f"    Category     : {rec['Category']} ({rec['Cultural_Archetype']})")
        print(f"    Match Score  : {rec['Match_Score']} pts")
        print(f"    Image        : {rec['Image_Front_Ref']}")
        print(f"    Description  : {rec['Description'][:85]}...")
    print("\n=========================================================\n")
