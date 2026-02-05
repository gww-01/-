from pydantic import BaseModel
from typing import Optional, List
from decimal import Decimal
from datetime import datetime

class RegionBase(BaseModel):
    code: str
    name: str
    level: int
    region_type: Optional[str] = None
    population: Optional[int] = None
    area: Optional[Decimal] = None

class RegionResponse(RegionBase):
    id: int
    center_lat: Optional[Decimal] = None
    center_lng: Optional[Decimal] = None
    
    class Config:
        from_attributes = True

class DashboardStats(BaseModel):
    total_hospitals: int
    total_beds: int
    total_doctors: int
    avg_beds_per_1000: float
    avg_doctors_per_1000: float
    gini_coefficient: float
    medical_desert_count: int

class ResourceTrend(BaseModel):
    year: int
    hospital_count: int
    bed_count: int
    doctor_count: int
    beds_per_1000: float
    doctors_per_1000: float

class EquityMetrics(BaseModel):
    region_name: str
    gini_coefficient: float
    theil_index: float
    moran_i: float
    year: int

class AccessibilityMetrics(BaseModel):
    region_name: str
    nearest_distance: float
    nearest_time: float
    access_index: float
    is_medical_desert: bool
    year: int

class PredictionItem(BaseModel):
    year: int
    predicted_value: float
    confidence_lower: float
    confidence_upper: float

class OptimizationSuggestionItem(BaseModel):
    id: int
    title: str
    description: str
    priority: int
    suggestion_type: str
    expected_improvement: float
    lat: Optional[float] = None
    lng: Optional[float] = None
