from sqlalchemy import Column, Integer, String, DECIMAL, TIMESTAMP, Text, Enum, Boolean, ForeignKey, JSON
from sqlalchemy.sql import func
from app.core.database import Base

class Region(Base):
    __tablename__ = "regions"
    
    id = Column(Integer, primary_key=True, index=True)
    code = Column(String(20), unique=True, nullable=False)
    name = Column(String(100), nullable=False)
    parent_code = Column(String(20))
    level = Column(Integer)
    region_type = Column(Enum('east', 'central', 'west', 'northeast'))
    urban_rural = Column(Enum('urban', 'rural'))
    population = Column(Integer)
    area = Column(DECIMAL(10, 2))
    center_lat = Column(DECIMAL(10, 6))
    center_lng = Column(DECIMAL(10, 6))
    boundary_geojson = Column(Text)
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class MedicalInstitution(Base):
    __tablename__ = "medical_institutions"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(200), nullable=False)
    code = Column(String(50), unique=True)
    region_code = Column(String(20), ForeignKey("regions.code"))
    level = Column(Enum('三级甲等', '三级乙等', '二级甲等', '二级乙等', '一级', '未定级', '基层'))
    type = Column(Enum('综合医院', '专科医院', '中医院', '妇幼保健院', '社区卫生服务中心', '乡镇卫生院', '村卫生室', '诊所'))
    category = Column(Enum('public', 'private'))
    address = Column(String(300))
    lat = Column(DECIMAL(10, 6))
    lng = Column(DECIMAL(10, 6))
    beds = Column(Integer)
    doctors = Column(Integer)
    nurses = Column(Integer)
    departments = Column(Text)
    is_medical_insurance = Column(Boolean, default=True)
    phone = Column(String(50))
    status = Column(Integer, default=1)
    data_year = Column(Integer)
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class PopulationData(Base):
    __tablename__ = "population_data"
    
    id = Column(Integer, primary_key=True, index=True)
    region_code = Column(String(20), ForeignKey("regions.code"), nullable=False)
    year = Column(Integer, nullable=False)
    total_population = Column(Integer)
    urban_population = Column(Integer)
    rural_population = Column(Integer)
    age_0_14 = Column(Integer)
    age_15_64 = Column(Integer)
    age_65_plus = Column(Integer)
    birth_rate = Column(DECIMAL(5, 2))
    death_rate = Column(DECIMAL(5, 2))
    gdp = Column(DECIMAL(15, 2))
    per_capita_income = Column(DECIMAL(10, 2))
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class MedicalResourceStats(Base):
    __tablename__ = "medical_resource_stats"
    
    id = Column(Integer, primary_key=True, index=True)
    region_code = Column(String(20), ForeignKey("regions.code"), nullable=False)
    year = Column(Integer, nullable=False)
    hospital_count = Column(Integer, default=0)
    bed_count = Column(Integer, default=0)
    doctor_count = Column(Integer, default=0)
    nurse_count = Column(Integer, default=0)
    beds_per_1000 = Column(DECIMAL(6, 2))
    doctors_per_1000 = Column(DECIMAL(6, 2))
    nurses_per_1000 = Column(DECIMAL(6, 2))
    institution_density = Column(DECIMAL(8, 4))
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class EquityIndex(Base):
    __tablename__ = "equity_indices"
    
    id = Column(Integer, primary_key=True, index=True)
    region_code = Column(String(20), ForeignKey("regions.code"))
    year = Column(Integer, nullable=False)
    gini_coefficient = Column(DECIMAL(5, 4))
    theil_index = Column(DECIMAL(8, 4))
    theil_between = Column(DECIMAL(8, 4))
    theil_within = Column(DECIMAL(8, 4))
    concentration_index = Column(DECIMAL(5, 4))
    dissimilarity_index = Column(DECIMAL(5, 4))
    moran_i = Column(DECIMAL(5, 4))
    z_score = Column(DECIMAL(6, 4))
    p_value = Column(DECIMAL(6, 4))
    analysis_level = Column(Enum('national', 'province', 'city', 'county'))
    resource_type = Column(Enum('beds', 'doctors', 'hospitals', 'nurses'))
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class AccessibilityResult(Base):
    __tablename__ = "accessibility_results"
    
    id = Column(Integer, primary_key=True, index=True)
    region_code = Column(String(20), ForeignKey("regions.code"), nullable=False)
    year = Column(Integer, nullable=False)
    analysis_type = Column(Enum('buffer', 'network', '2sfca', 'huff'))
    nearest_distance = Column(DECIMAL(8, 2))
    nearest_time = Column(DECIMAL(6, 2))
    access_index = Column(DECIMAL(8, 4))
    buffer_5km_count = Column(Integer)
    buffer_15km_count = Column(Integer)
    buffer_30km_count = Column(Integer)
    is_medical_desert = Column(Boolean, default=False)
    population_covered = Column(Integer)
    supply_demand_ratio = Column(DECIMAL(6, 2))
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class SpatialAnalysis(Base):
    __tablename__ = "spatial_analysis"
    
    id = Column(Integer, primary_key=True, index=True)
    region_code = Column(String(20), ForeignKey("regions.code"))
    year = Column(Integer, nullable=False)
    analysis_type = Column(Enum('hotspot', 'cluster', 'trend', 'kernel_density'))
    cluster_type = Column(Enum('HH', 'LL', 'HL', 'LH', 'NS'))
    gi_zscore = Column(DECIMAL(6, 4))
    kernel_density_value = Column(DECIMAL(10, 6))
    trend_slope = Column(DECIMAL(8, 4))
    p_value = Column(DECIMAL(6, 4))
    result_geojson = Column(Text)
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class PredictionResult(Base):
    __tablename__ = "prediction_results"
    
    id = Column(Integer, primary_key=True, index=True)
    region_code = Column(String(20), ForeignKey("regions.code"), nullable=False)
    base_year = Column(Integer, nullable=False)
    target_year = Column(Integer, nullable=False)
    prediction_type = Column(Enum('resource', 'accessibility', 'population', 'demand_gap'))
    model_type = Column(Enum('arima', 'lstm', 'linear', 'exponential'))
    predicted_value = Column(DECIMAL(12, 2))
    confidence_lower = Column(DECIMAL(12, 2))
    confidence_upper = Column(DECIMAL(12, 2))
    accuracy = Column(DECIMAL(5, 4))
    scenario_params = Column(JSON)
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class OptimizationSuggestion(Base):
    __tablename__ = "optimization_suggestions"
    
    id = Column(Integer, primary_key=True, index=True)
    region_code = Column(String(20), ForeignKey("regions.code"), nullable=False)
    suggestion_type = Column(Enum('new_facility', 'upgrade', 'resource_reallocation', 'road_improvement'))
    priority = Column(Integer, default=5)
    title = Column(String(200))
    description = Column(Text)
    expected_beds = Column(Integer)
    expected_doctors = Column(Integer)
    estimated_cost = Column(DECIMAL(12, 2))
    expected_improvement = Column(DECIMAL(5, 2))
    lat = Column(DECIMAL(10, 6))
    lng = Column(DECIMAL(10, 6))
    status = Column(Enum('pending', 'approved', 'implemented', 'rejected'), default='pending')
    created_at = Column(TIMESTAMP, server_default=func.now())
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class SystemConfig(Base):
    __tablename__ = "system_config"
    
    id = Column(Integer, primary_key=True, index=True)
    config_key = Column(String(50), unique=True, nullable=False)
    config_value = Column(Text)
    description = Column(String(200))
    updated_at = Column(TIMESTAMP, server_default=func.now(), onupdate=func.now())

class DataUpdateLog(Base):
    __tablename__ = "data_update_logs"
    
    id = Column(Integer, primary_key=True, index=True)
    table_name = Column(String(50))
    operation_type = Column(Enum('insert', 'update', 'delete', 'import'))
    record_count = Column(Integer)
    operator = Column(String(50))
    details = Column(Text)
    created_at = Column(TIMESTAMP, server_default=func.now())
