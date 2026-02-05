from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.core.database import get_db
from app.models.models import MedicalResourceStats, Region
from sqlalchemy import func

router = APIRouter()

@router.get("/institutions")
def query_institutions(
    region_code: Optional[str] = Query(None),
    level: Optional[str] = Query(None),
    institution_type: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    keyword: Optional[str] = Query(None),
    page: int = Query(1),
    page_size: int = Query(20),
    db: Session = Depends(get_db)
):
    query = db.query(MedicalResourceStats, Region.name.label("region_name")).join(
        Region, MedicalResourceStats.region_code == Region.code
    )
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    if year:
        query = query.filter(MedicalResourceStats.year == year)
    
    total = query.count()
    results = query.offset((page - 1) * page_size).limit(page_size).all()
    
    return {
        "total": total,
        "page": page,
        "page_size": page_size,
        "data": [
            {
                "id": r[0].id,
                "name": r.region_name,
                "region_name": r.region_name,
                "beds": r[0].bed_count,
                "doctors": r[0].doctor_count,
            }
            for r in results
        ]
    }

@router.get("/resource-stats")
def query_resource_stats(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(
        MedicalResourceStats,
        Region.name.label("region_name")
    ).join(Region, MedicalResourceStats.region_code == Region.code)
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    if year:
        query = query.filter(MedicalResourceStats.year == year)
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "hospital_count": r[0].hospital_count,
            "bed_count": r[0].bed_count,
            "doctor_count": r[0].doctor_count,
            "beds_per_1000": float(r[0].beds_per_1000) if r[0].beds_per_1000 else 0,
            "doctors_per_1000": float(r[0].doctors_per_1000) if r[0].doctors_per_1000 else 0
        }
        for r in results
    ]

@router.get("/population")
def query_population(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(
        MedicalResourceStats,
        Region.name.label("region_name")
    ).join(Region, MedicalResourceStats.region_code == Region.code)
    
    if region_code:
        query = query.filter(MedicalResourceStats.region_code.like(f"{region_code}%"))
    if year:
        query = query.filter(MedicalResourceStats.year == year)
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "total_population": r[0].bed_count,
            "urban_population": r[0].bed_count,
            "rural_population": r[0].bed_count,
            "gdp": float(r[0].bed_count or 0)
        }
        for r in results
    ]

@router.get("/regions")
def get_regions(
    parent_code: Optional[str] = Query(None),
    level: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    query = db.query(Region)
    
    if parent_code:
        query = query.filter(Region.parent_code == parent_code)
    if level:
        query = query.filter(Region.level == level)
    
    regions = query.all()
    
    return [
        {
            "code": r.code,
            "name": r.name,
            "parent_code": r.parent_code,
            "level": r.level,
            "region_type": r.region_type
        }
        for r in regions
    ]
