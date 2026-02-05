from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.core.database import get_db
from app.models.models import MedicalResourceStats, Region, EquityIndex, AccessibilityResult
from sqlalchemy import func

router = APIRouter()

@router.get("/stats")
def get_dashboard_stats(
    year: Optional[int] = Query(None),
    region_code: Optional[str] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(MedicalResourceStats)
    
    if year:
        query = query.filter(MedicalResourceStats.year == year)
    else:
        max_year = db.query(func.max(MedicalResourceStats.year)).scalar()
        query = query.filter(MedicalResourceStats.year == max_year)
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    
    stats = query.all()
    
    if not stats:
        return {
            "total_hospitals": 0,
            "total_beds": 0,
            "total_doctors": 0,
            "avg_beds_per_1000": 0.0,
            "avg_doctors_per_1000": 0.0,
            "gini_coefficient": 0.0,
            "medical_desert_count": 0
        }
    
    total_hospitals = sum(int(s.hospital_count or 0) for s in stats)
    total_beds = sum(int(s.bed_count or 0) for s in stats)
    total_doctors = sum(int(s.doctor_count or 0) for s in stats)
    
    avg_beds = sum(float(s.beds_per_1000 or 0) for s in stats) / len(stats) if stats else 0
    avg_doctors = sum(float(s.doctors_per_1000 or 0) for s in stats) / len(stats) if stats else 0
    
    current_year = year or db.query(func.max(EquityIndex.year)).scalar()
    gini = db.query(EquityIndex).filter(
        EquityIndex.year == current_year,
        EquityIndex.region_code == region_code if region_code else EquityIndex.region_code.is_(None)
    ).first()
    
    desert_count = db.query(func.count(AccessibilityResult.id)).filter(
        AccessibilityResult.year == current_year,
        AccessibilityResult.is_medical_desert == True
    ).scalar() or 0
    
    return {
        "total_hospitals": total_hospitals,
        "total_beds": total_beds,
        "total_doctors": total_doctors,
        "avg_beds_per_1000": round(avg_beds, 2),
        "avg_doctors_per_1000": round(avg_doctors, 2),
        "gini_coefficient": round(float(gini.gini_coefficient), 4) if gini and gini.gini_coefficient else 0.0,
        "medical_desert_count": int(desert_count)
    }

@router.get("/trends")
def get_resource_trends(
    region_code: Optional[str] = Query(None),
    years: Optional[int] = Query(5),
    db: Session = Depends(get_db)
):
    query = db.query(MedicalResourceStats)
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    
    max_year = db.query(func.max(MedicalResourceStats.year)).scalar()
    if max_year:
        query = query.filter(MedicalResourceStats.year >= max_year - years + 1)
    
    query = query.order_by(MedicalResourceStats.year)
    stats = query.all()
    
    return [
        {
            "year": int(s.year),
            "hospital_count": int(s.hospital_count or 0),
            "bed_count": int(s.bed_count or 0),
            "doctor_count": int(s.doctor_count or 0),
            "beds_per_1000": float(s.beds_per_1000) if s.beds_per_1000 else 0.0,
            "doctors_per_1000": float(s.doctors_per_1000) if s.doctors_per_1000 else 0.0
        }
        for s in stats
    ]

@router.get("/region-ranking")
def get_region_ranking(
    metric: str = Query("doctors_per_1000"),
    year: Optional[int] = Query(None),
    limit: int = Query(10),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(MedicalResourceStats.year)).scalar()
    
    query = db.query(
        MedicalResourceStats,
        Region.name.label("region_name")
    ).join(Region, MedicalResourceStats.region_code == Region.code).filter(
        MedicalResourceStats.year == year
    )
    
    if metric == "doctors_per_1000":
        query = query.order_by(MedicalResourceStats.doctors_per_1000.desc())
    elif metric == "beds_per_1000":
        query = query.order_by(MedicalResourceStats.beds_per_1000.desc())
    else:
        query = query.order_by(MedicalResourceStats.hospital_count.desc())
    
    results = query.limit(limit).all()
    
    return [
        {
            "region_name": r.region_name,
            "value": float(getattr(r[0], metric)) if getattr(r[0], metric) else 0,
            "year": year
        }
        for r in results
    ]
