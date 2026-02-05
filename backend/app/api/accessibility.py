from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.core.database import get_db
from app.models.models import AccessibilityResult, Region
from sqlalchemy import func

router = APIRouter()

@router.get("/buffer-analysis")
def get_buffer_analysis(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(AccessibilityResult.year)).scalar()
    
    query = db.query(
        AccessibilityResult,
        Region.name.label("region_name")
    ).join(Region, AccessibilityResult.region_code == Region.code).filter(
        AccessibilityResult.year == year,
        AccessibilityResult.analysis_type == "buffer"
    )
    
    if region_code:
        query = query.filter(AccessibilityResult.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "buffer_5km_count": r[0].buffer_5km_count or 0,
            "buffer_15km_count": r[0].buffer_15km_count or 0,
            "buffer_30km_count": r[0].buffer_30km_count or 0,
            "nearest_distance": float(r[0].nearest_distance) if r[0].nearest_distance else 0
        }
        for r in results
    ]

@router.get("/network-analysis")
def get_network_analysis(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(AccessibilityResult.year)).scalar()
    
    query = db.query(
        AccessibilityResult,
        Region.name.label("region_name")
    ).join(Region, AccessibilityResult.region_code == Region.code).filter(
        AccessibilityResult.year == year,
        AccessibilityResult.analysis_type == "network"
    )
    
    if region_code:
        query = query.filter(AccessibilityResult.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "nearest_time": float(r[0].nearest_time) if r[0].nearest_time else 0,
            "nearest_distance": float(r[0].nearest_distance) if r[0].nearest_distance else 0,
            "is_medical_desert": r[0].is_medical_desert
        }
        for r in results
    ]

@router.get("/2sfca-analysis")
def get_2sfca_analysis(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(AccessibilityResult.year)).scalar()
    
    query = db.query(
        AccessibilityResult,
        Region.name.label("region_name")
    ).join(Region, AccessibilityResult.region_code == Region.code).filter(
        AccessibilityResult.year == year,
        AccessibilityResult.analysis_type == "2sfca"
    )
    
    if region_code:
        query = query.filter(AccessibilityResult.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "access_index": float(r[0].access_index) if r[0].access_index else 0,
            "supply_demand_ratio": float(r[0].supply_demand_ratio) if r[0].supply_demand_ratio else 0,
            "population_covered": r[0].population_covered or 0,
            "is_medical_desert": r[0].is_medical_desert
        }
        for r in results
    ]

@router.get("/accessibility-summary")
def get_accessibility_summary(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(AccessibilityResult.year)).scalar()
    
    query = db.query(AccessibilityResult).filter(AccessibilityResult.year == year)
    
    if region_code:
        query = query.filter(AccessibilityResult.region_code.like(f"{region_code}%"))
    
    total_count = query.count()
    desert_count = query.filter(AccessibilityResult.is_medical_desert == True).count()
    
    avg_time = db.query(func.avg(AccessibilityResult.nearest_time)).filter(
        AccessibilityResult.year == year,
        AccessibilityResult.analysis_type == "network"
    ).scalar()
    
    avg_access_index = db.query(func.avg(AccessibilityResult.access_index)).filter(
        AccessibilityResult.year == year,
        AccessibilityResult.analysis_type == "2sfca"
    ).scalar()
    
    return {
        "year": year,
        "total_regions": total_count,
        "medical_desert_count": desert_count,
        "medical_desert_rate": round(desert_count / total_count * 100, 2) if total_count > 0 else 0,
        "avg_nearest_time": round(float(avg_time), 2) if avg_time else 0,
        "avg_access_index": round(float(avg_access_index), 4) if avg_access_index else 0
    }
