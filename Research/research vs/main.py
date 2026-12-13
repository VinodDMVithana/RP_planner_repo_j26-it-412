"""
FastAPI Backend Server for Hairstyle Recommendation System
Bridges Flutter Mobile App with Hierarchical ML Classifier & Cosmetology Engine
"""

import glob
import os
from typing import List, Optional
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import joblib
import pandas as pd
from pydantic import BaseModel, Field
from recommendation_engine import get_hairstyle_recommendations

app = FastAPI(
    title="Bridal & Event Hairstyle Recommender API",
    description="Hierarchical ML & Cosmetology Knowledge-Based Recommendation Engine",
    version="2.1.0",
)

# CORS setup
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Static assets directory
base_dir = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else os.getcwd()
assets_dir = os.path.join(base_dir, "assets")
os.makedirs(os.path.join(assets_dir, "hairstyles"), exist_ok=True)
app.mount("/assets", StaticFiles(directory=assets_dir), name="assets")

# Load Hierarchical ML Model Artifact
MODEL_PATH = os.path.join(base_dir, "hairstyle_recommender_model.joblib")
if not os.path.exists(MODEL_PATH):
  raise FileNotFoundError(
      f"Model file '{MODEL_PATH}' not found! Run train_model.py first."
  )

print(f"--> Loading ML model artifact: {MODEL_PATH}...")
ml_model = joblib.load(MODEL_PATH)
print("--> ML Model loaded successfully!")


# Exact Dataset Value Schemas
class ConsultationRequest(BaseModel):
  Face_shape: str = Field(..., example="Oval")
  Face_Ratio: str = Field("Balanced", example="Balanced")
  Forehead_Width: str = Field("Medium", example="Medium")
  Ears_Prominence: str = Field("Flush(Normal)", example="Flush(Normal)")
  Hair_Type: str = Field(..., example="Wavy")
  Hair_Length: str = Field(..., example="Waist Length")
  Hair_Thickness: str = Field("Soft Mid Thick", example="Soft Mid Thick")
  Dress_Code: str = Field("Formal", example="Formal")
  Dress_Type: str = Field(..., example="Saree")
  Dress_Subtype: str = Field("Kandyan Style", example="Kandyan Style")
  Dress_Neckline: str = Field(..., example="High Closed")
  Age_Category: str = Field("25-40", example="25-40")
  User_Preferences: str = Field("Half-Updo", example="Half-Updo")
  Back_Preference: str = Field("Show Back", example="Show Back")


class HairstyleItem(BaseModel):
  Hairstyle_ID: str
  Hairstyle_Name: str
  Category: str
  Cultural_Archetype: str
  Min_Hair_Length: str
  Recommendation_Type: str
  Image_URL: str
  Image_Back_URL: Optional[str] = None
  Description: str


class RecommendationResponse(BaseModel):
  status: str
  total_recommendations: int
  predicted_categories: List[str]
  data: List[HairstyleItem]


@app.get("/")
def root():
  return {
      "project": "Bridal Hairstyle Recommendation Engine",
      "status": "Online",
      "model_accuracy": "94.88%",
  }


@app.post("/recommend", response_model=RecommendationResponse)
def get_recommendations(profile: ConsultationRequest):
  try:
    input_dict = {
        "Face_shape": profile.Face_shape,
        "Face_Ratio": profile.Face_Ratio,
        "Forehead_Width": profile.Forehead_Width,
        "Ears_Prominence": profile.Ears_Prominence,
        "Hair_Type": profile.Hair_Type,
        "Hair_Length": profile.Hair_Length,
        "Hair_Thickness": profile.Hair_Thickness,
        "Dress_Code": profile.Dress_Code,
        "Dress_Type": profile.Dress_Type,
        "Dress_Subtype": profile.Dress_Subtype,
        "Dress_Neckline": profile.Dress_Neckline,
        "Age_Category": profile.Age_Category,
        "User_Preferences": profile.User_Preferences,
        "Back_Preference": profile.Back_Preference,
    }
    input_df = pd.DataFrame([input_dict])

    # 1. ML Model predicts the 4 optimal styling categories
    predicted_cats = ml_model.predict(input_df)[0]
    cat1, cat2, cat3, cat4 = (
        str(predicted_cats[0]),
        str(predicted_cats[1]),
        str(predicted_cats[2]),
        str(predicted_cats[3]),
    )

    # 2. Enrich profile for knowledge-based selection
    profile_enriched = {
        **input_dict,
        "Expert_Category_Choice_1": cat1,
        "Expert_Category_Choice_2": cat2,
        "Predicted_Categories": [cat1, cat2, cat3, cat4],
    }

    # 3. Retrieve ranked hairstyles within predicted categories
    scored_recommendations = get_hairstyle_recommendations(profile_enriched)

    # 4. Format items with clean image paths
    items = []
    for rec in scored_recommendations:
      raw_img = rec.get(
          "Image_Front_Ref",
          rec.get("Image_Ref", "assets/hairstyles/default_placeholder.jpg"),
      )
      clean_img = raw_img.replace("\\", "/")
      if not clean_img.startswith("/"):
        clean_img = f"/{clean_img}"

      items.append(
          HairstyleItem(
              Hairstyle_ID=rec.get("Hairstyle_ID", "HS_000"),
              Hairstyle_Name=rec.get(
                  "Hairstyle_Name", "Hairstyle Recommendation"
              ),
              Category=rec.get("Category", "Event Style"),
              Cultural_Archetype=rec.get("Cultural_Archetype", "Standard"),
              Min_Hair_Length=str(
                  rec.get("Min_Hair_Length", "Shoulder Length")
              ),
              Recommendation_Type=rec.get(
                  "Recommendation_Type", "Recommended Style"
              ),
              Image_URL=clean_img,
              Image_Back_URL=None,
              Description=str(rec.get("Description", "")),
          )
      )

    return RecommendationResponse(
        status="success",
        total_recommendations=len(items),
        predicted_categories=[cat1, cat2, cat3, cat4],
        data=items,
    )
  except Exception as e:
    raise HTTPException(status_code=500, detail=str(e))


if __name__ == "__main__":
  import uvicorn

  uvicorn.run(app, host="0.0.0.0", port=8000)
