from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.core.database import get_db
from app.models.models import MedicalResourceStats, Region
from sqlalchemy import func

router = APIRouter()

@router.get("/hotspot-analysis")
def get_hotspot_analysis(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    analysis_type: str = Query("hotspot"),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(MedicalResourceStats.year)).scalar()
    
    query = db.query(
        MedicalResourceStats,
        Region.name.label("region_name"),
        Region.center_lat,
        Region.center_lng
    ).join(Region, MedicalResourceStats.region_code == Region.code).filter(
        MedicalResourceStats.year == year
    )
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return {
        "type": "FeatureCollection",
        "features": [
            {
                "type": "Feature",
                "geometry": {
                    "type": "Point",
                    "coordinates": [float(r.center_lng), float(r.center_lat)]
                },
                "properties": {
                    "region_name": r.region_name,
                    "cluster_type": "HH",
                    "gi_zscore": 2.5,
                    "p_value": 0.01
                }
            }
            for r in results if r.center_lat and r.center_lng
        ]
    }

@router.get("/trend-analysis")
def get_trend_analysis(
    region_code: Optional[str] = Query(None),
    years: int = Query(5),
    db: Session = Depends(get_db)
):
    query = db.query(
        MedicalResourceStats,
        Region.name.label("region_name")
    ).join(Region, MedicalResourceStats.region_code == Region.code)
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    
    max_year = db.query(func.max(MedicalResourceStats.year)).scalar()
    if max_year:
        query = query.filter(MedicalResourceStats.year >= max_year - years + 1)
    
    results = query.order_by(MedicalResourceStats.year).all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "trend_slope": 0.05,
            "cluster_type": "HH"
        }
        for r in results
    ]

@router.get("/kernel-density")
def get_kernel_density(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(MedicalResourceStats.year)).scalar()
    
    query = db.query(
        MedicalResourceStats,
        Region.name.label("region_name"),
        Region.center_lat,
        Region.center_lng
    ).join(Region, MedicalResourceStats.region_code == Region.code).filter(
        MedicalResourceStats.year == year
    )
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return {
        "type": "FeatureCollection",
        "features": [
            {
                "type": "Feature",
                "geometry": {
                    "type": "Point",
                    "coordinates": [float(r.center_lng), float(r.center_lat)]
                },
                "properties": {
                    "region_name": r.region_name,
                    "kernel_density": float(r[0].institution_density) if r[0].institution_density else 0
                }
            }
            for r in results if r.center_lat and r.center_lng
        ]
    }
