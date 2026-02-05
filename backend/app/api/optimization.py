from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.core.database import get_db
from app.models.models import OptimizationSuggestion, Region
from sqlalchemy import func

router = APIRouter()

@router.get("/suggestions")
def get_optimization_suggestions(
    region_code: Optional[str] = Query(None),
    suggestion_type: Optional[str] = Query(None),
    status: Optional[str] = Query(None),
    limit: int = Query(20),
    db: Session = Depends(get_db)
):
    query = db.query(
        OptimizationSuggestion,
        Region.name.label("region_name")
    ).join(Region, OptimizationSuggestion.region_code == Region.code)
    
    if region_code:
        query = query.filter(OptimizationSuggestion.region_code.like(f"{region_code}%"))
    if suggestion_type:
        query = query.filter(OptimizationSuggestion.suggestion_type == suggestion_type)
    if status:
        query = query.filter(OptimizationSuggestion.status == status)
    
    query = query.order_by(OptimizationSuggestion.priority.desc())
    results = query.limit(limit).all()
    
    return [
        {
            "id": r[0].id,
            "region_name": r.region_name,
            "title": r[0].title,
            "description": r[0].description,
            "suggestion_type": r[0].suggestion_type,
            "priority": r[0].priority,
            "expected_beds": r[0].expected_beds,
            "expected_doctors": r[0].expected_doctors,
            "estimated_cost": float(r[0].estimated_cost) if r[0].estimated_cost else 0,
            "expected_improvement": float(r[0].expected_improvement) if r[0].expected_improvement else 0,
            "lat": float(r[0].lat) if r[0].lat else None,
            "lng": float(r[0].lng) if r[0].lng else None,
            "status": r[0].status
        }
        for r in results
    ]

@router.get("/what-if-analysis")
def get_what_if_analysis(
    region_code: str = Query(...),
    new_facilities: int = Query(0),
    new_beds: int = Query(0),
    road_improvement: bool = Query(False),
    db: Session = Depends(get_db)
):
    current = db.query(OptimizationSuggestion).filter(
        OptimizationSuggestion.region_code == region_code,
        OptimizationSuggestion.status == "implemented"
    ).count()
    
    estimated_improvement = new_facilities * 5 + new_beds * 0.01
    if road_improvement:
        estimated_improvement += 10
    
    return {
        "region_code": region_code,
        "scenario": {
            "new_facilities": new_facilities,
            "new_beds": new_beds,
            "road_improvement": road_improvement
        },
        "estimated_improvement": round(estimated_improvement, 2),
        "estimated_cost": new_facilities * 5000 + new_beds * 50 + (2000 if road_improvement else 0),
        "affected_population": new_facilities * 10000
    }

@router.get("/optimal-locations")
def get_optimal_locations(
    region_code: Optional[str] = Query(None),
    limit: int = Query(10),
    db: Session = Depends(get_db)
):
    query = db.query(
        OptimizationSuggestion,
        Region.name.label("region_name")
    ).join(Region, OptimizationSuggestion.region_code == Region.code).filter(
        OptimizationSuggestion.suggestion_type == "new_facility"
    )
    
    if region_code:
        query = query.filter(OptimizationSuggestion.region_code.like(f"{region_code}%"))
    
    query = query.order_by(OptimizationSuggestion.priority.desc())
    results = query.limit(limit).all()
    
    return {
        "type": "FeatureCollection",
        "features": [
            {
                "type": "Feature",
                "geometry": {
                    "type": "Point",
                    "coordinates": [float(r[0].lng), float(r[0].lat)]
                },
                "properties": {
                    "id": r[0].id,
                    "region_name": r.region_name,
                    "title": r[0].title,
                    "priority": r[0].priority,
                    "expected_beds": r[0].expected_beds,
                    "expected_doctors": r[0].expected_doctors,
                    "estimated_cost": float(r[0].estimated_cost) if r[0].estimated_cost else 0,
                    "expected_improvement": float(r[0].expected_improvement) if r[0].expected_improvement else 0
                }
            }
            for r in results if r[0].lat and r[0].lng
        ]
    }
