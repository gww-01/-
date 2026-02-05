from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.core.database import get_db
from app.models.models import PredictionResult, Region
from sqlalchemy import func

router = APIRouter()

@router.get("/resource-prediction")
def get_resource_prediction(
    region_code: Optional[str] = Query(None),
    prediction_type: str = Query("resource"),
    db: Session = Depends(get_db)
):
    query = db.query(
        PredictionResult,
        Region.name.label("region_name")
    ).join(Region, PredictionResult.region_code == Region.code).filter(
        PredictionResult.prediction_type == prediction_type
    )
    
    if region_code:
        query = query.filter(PredictionResult.region_code.like(f"{region_code}%"))
    
    results = query.order_by(PredictionResult.target_year).all()
    
    return [
        {
            "region_name": r.region_name,
            "base_year": r[0].base_year,
            "target_year": r[0].target_year,
            "predicted_value": float(r[0].predicted_value) if r[0].predicted_value else 0,
            "confidence_lower": float(r[0].confidence_lower) if r[0].confidence_lower else 0,
            "confidence_upper": float(r[0].confidence_upper) if r[0].confidence_upper else 0,
            "accuracy": float(r[0].accuracy) if r[0].accuracy else 0,
            "model_type": r[0].model_type
        }
        for r in results
    ]

@router.get("/demand-gap-prediction")
def get_demand_gap_prediction(
    region_code: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(
        PredictionResult,
        Region.name.label("region_name")
    ).join(Region, PredictionResult.region_code == Region.code).filter(
        PredictionResult.prediction_type == "demand_gap"
    )
    
    if region_code:
        query = query.filter(PredictionResult.region_code.like(f"{region_code}%"))
    
    results = query.order_by(PredictionResult.target_year).all()
    
    return [
        {
            "region_name": r.region_name,
            "base_year": r[0].base_year,
            "target_year": r[0].target_year,
            "predicted_gap": float(r[0].predicted_value) if r[0].predicted_value else 0,
            "confidence_lower": float(r[0].confidence_lower) if r[0].confidence_lower else 0,
            "confidence_upper": float(r[0].confidence_upper) if r[0].confidence_upper else 0
        }
        for r in results
    ]

@router.get("/accessibility-prediction")
def get_accessibility_prediction(
    region_code: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(
        PredictionResult,
        Region.name.label("region_name")
    ).join(Region, PredictionResult.region_code == Region.code).filter(
        PredictionResult.prediction_type == "accessibility"
    )
    
    if region_code:
        query = query.filter(PredictionResult.region_code.like(f"{region_code}%"))
    
    results = query.order_by(PredictionResult.target_year).all()
    
    return [
        {
            "region_name": r.region_name,
            "base_year": r[0].base_year,
            "target_year": r[0].target_year,
            "predicted_accessibility": float(r[0].predicted_value) if r[0].predicted_value else 0,
            "confidence_lower": float(r[0].confidence_lower) if r[0].confidence_lower else 0,
            "confidence_upper": float(r[0].confidence_upper) if r[0].confidence_upper else 0
        }
        for r in results
    ]
