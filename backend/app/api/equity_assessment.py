from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.core.database import get_db
from app.models.models import MedicalResourceStats, Region, EquityIndex, AccessibilityResult
from sqlalchemy import func

router = APIRouter()

@router.get("/gini-coefficient")
def get_gini_coefficient(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    resource_type: str = Query("doctors"),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(EquityIndex.year)).scalar()
    
    query = db.query(
        EquityIndex,
        Region.name.label("region_name")
    ).join(Region, EquityIndex.region_code == Region.code).filter(
        EquityIndex.year == year,
        EquityIndex.resource_type == resource_type
    )
    
    if region_code:
        query = query.filter(EquityIndex.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "region_code": r[0].region_code,
            "year": r[0].year,
            "gini_coefficient": float(r[0].gini_coefficient) if r[0].gini_coefficient else 0,
            "resource_type": r[0].resource_type
        }
        for r in results
    ]

@router.get("/theil-index")
def get_theil_index(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(EquityIndex.year)).scalar()
    
    query = db.query(
        EquityIndex,
        Region.name.label("region_name")
    ).join(Region, EquityIndex.region_code == Region.code).filter(
        EquityIndex.year == year
    )
    
    if region_code:
        query = query.filter(EquityIndex.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "theil_index": float(r[0].theil_index) if r[0].theil_index else 0,
            "theil_between": float(r[0].theil_between) if r[0].theil_between else 0,
            "theil_within": float(r[0].theil_within) if r[0].theil_within else 0,
            "resource_type": r[0].resource_type
        }
        for r in results
    ]

@router.get("/moran-index")
def get_moran_index(
    region_code: Optional[str] = Query(None),
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(EquityIndex.year)).scalar()
    
    query = db.query(
        EquityIndex,
        Region.name.label("region_name")
    ).join(Region, EquityIndex.region_code == Region.code).filter(
        EquityIndex.year == year
    )
    
    if region_code:
        query = query.filter(EquityIndex.region_code.like(f"{region_code}%"))
    
    results = query.all()
    
    return [
        {
            "region_name": r.region_name,
            "year": r[0].year,
            "moran_i": float(r[0].moran_i) if r[0].moran_i else 0,
            "z_score": float(r[0].z_score) if r[0].z_score else 0,
            "p_value": float(r[0].p_value) if r[0].p_value else 0,
            "resource_type": r[0].resource_type
        }
        for r in results
    ]

@router.get("/equity-summary")
def get_equity_summary(
    year: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    if not year:
        year = db.query(func.max(EquityIndex.year)).scalar()
    
    national = db.query(EquityIndex).filter(
        EquityIndex.year == year,
        EquityIndex.region_code.is_(None)
    ).all()
    
    return {
        "year": year,
        "national_metrics": [
            {
                "resource_type": n.resource_type,
                "gini_coefficient": float(n.gini_coefficient) if n.gini_coefficient else 0,
                "theil_index": float(n.theil_index) if n.theil_index else 0,
                "moran_i": float(n.moran_i) if n.moran_i else 0
            }
            for n in national
        ]
    }
