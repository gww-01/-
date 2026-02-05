-- 中国医疗资源公平性与可及性时空分析平台数据库结构
-- SQL Server 2019+
-- 使用 SQL Server 身份验证

-- 创建数据库
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'medical_resources')
BEGIN
    CREATE DATABASE medical_resources COLLATE Chinese_PRC_CI_AS;
END
GO

USE medical_resources;
GO

-- 1. 行政区划表
CREATE TABLE regions (
    id INT PRIMARY KEY IDENTITY(1,1),
    code VARCHAR(20) UNIQUE NOT NULL,
    name NVARCHAR(100) NOT NULL,
    parent_code VARCHAR(20) NULL,
    level TINYINT NULL,
    region_type VARCHAR(20) NULL CHECK (region_type IN ('east', 'central', 'west', 'northeast')),
    urban_rural VARCHAR(10) NULL CHECK (urban_rural IN ('urban', 'rural')),
    population INT NULL,
    area DECIMAL(10,2) NULL,
    center_lat DECIMAL(10,6) NULL,
    center_lng DECIMAL(10,6) NULL,
    boundary_geojson NVARCHAR(MAX) NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE()
);

CREATE INDEX idx_parent ON regions(parent_code);
CREATE INDEX idx_level ON regions(level);
CREATE INDEX idx_region_type ON regions(region_type);

EXEC sp_addextendedproperty 'MS_Description', '行政区划表', 'SCHEMA', 'dbo', 'TABLE', 'regions';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'code';
EXEC sp_addextendedproperty 'MS_Description', '名称', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'name';
EXEC sp_addextendedproperty 'MS_Description', '父级代码', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'parent_code';
EXEC sp_addextendedproperty 'MS_Description', '级别:1省/2市/3区县/4街道', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'level';
EXEC sp_addextendedproperty 'MS_Description', '区域类型:东/中/西/东北', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'region_type';
EXEC sp_addextendedproperty 'MS_Description', '城乡分类', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'urban_rural';
EXEC sp_addextendedproperty 'MS_Description', '人口数', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'population';
EXEC sp_addextendedproperty 'MS_Description', '面积(平方公里)', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'area';
EXEC sp_addextendedproperty 'MS_Description', '中心纬度', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'center_lat';
EXEC sp_addextendedproperty 'MS_Description', '中心经度', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'center_lng';
EXEC sp_addextendedproperty 'MS_Description', '边界GeoJSON', 'SCHEMA', 'dbo', 'TABLE', 'regions', 'COLUMN', 'boundary_geojson';
GO

-- 创建更新时间触发器
CREATE TRIGGER tr_regions_updated ON regions
AFTER UPDATE
AS
BEGIN
    UPDATE regions
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 2. 医疗机构表
CREATE TABLE medical_institutions (
    id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(200) NOT NULL,
    code VARCHAR(50) UNIQUE NULL,
    region_code VARCHAR(20) NULL,
    level NVARCHAR(20) NULL CHECK (level IN ('三级甲等', '三级乙等', '二级甲等', '二级乙等', '一级', '未定级', '基层')),
    type NVARCHAR(50) NULL CHECK (type IN ('综合医院', '专科医院', '中医院', '妇幼保健院', '社区卫生服务中心', '乡镇卫生院', '村卫生室', '诊所')),
    category VARCHAR(20) NULL CHECK (category IN ('public', 'private')),
    address NVARCHAR(300) NULL,
    lat DECIMAL(10,6) NULL,
    lng DECIMAL(10,6) NULL,
    beds INT NULL,
    doctors INT NULL,
    nurses INT NULL,
    departments NVARCHAR(MAX) NULL,
    is_medical_insurance BIT DEFAULT 1,
    phone VARCHAR(50) NULL,
    status TINYINT DEFAULT 1,
    data_year INT NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT fk_institutions_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

CREATE INDEX idx_institutions_region ON medical_institutions(region_code);
CREATE INDEX idx_institutions_level ON medical_institutions(level);
CREATE INDEX idx_institutions_type ON medical_institutions(type);
CREATE INDEX idx_institutions_location ON medical_institutions(lat, lng);
CREATE INDEX idx_institutions_year ON medical_institutions(data_year);

EXEC sp_addextendedproperty 'MS_Description', '医疗机构表', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions';
EXEC sp_addextendedproperty 'MS_Description', '机构名称', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'name';
EXEC sp_addextendedproperty 'MS_Description', '机构代码', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'code';
EXEC sp_addextendedproperty 'MS_Description', '所属行政区划', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '医院等级', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'level';
EXEC sp_addextendedproperty 'MS_Description', '机构类型', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'type';
EXEC sp_addextendedproperty 'MS_Description', '公立/民营', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'category';
EXEC sp_addextendedproperty 'MS_Description', '地址', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'address';
EXEC sp_addextendedproperty 'MS_Description', '纬度', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'lat';
EXEC sp_addextendedproperty 'MS_Description', '经度', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'lng';
EXEC sp_addextendedproperty 'MS_Description', '床位数', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'beds';
EXEC sp_addextendedproperty 'MS_Description', '医师数', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'doctors';
EXEC sp_addextendedproperty 'MS_Description', '护士数', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'nurses';
EXEC sp_addextendedproperty 'MS_Description', '科室信息JSON', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'departments';
EXEC sp_addextendedproperty 'MS_Description', '是否医保定点', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'is_medical_insurance';
EXEC sp_addextendedproperty 'MS_Description', '联系电话', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'phone';
EXEC sp_addextendedproperty 'MS_Description', '状态:1正常/0停用', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'status';
EXEC sp_addextendedproperty 'MS_Description', '数据年份', 'SCHEMA', 'dbo', 'TABLE', 'medical_institutions', 'COLUMN', 'data_year';
GO

CREATE TRIGGER tr_medical_institutions_updated ON medical_institutions
AFTER UPDATE
AS
BEGIN
    UPDATE medical_institutions
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 3. 人口数据表
CREATE TABLE population_data (
    id INT PRIMARY KEY IDENTITY(1,1),
    region_code VARCHAR(20) NOT NULL,
    year INT NOT NULL,
    total_population INT NULL,
    urban_population INT NULL,
    rural_population INT NULL,
    age_0_14 INT NULL,
    age_15_64 INT NULL,
    age_65_plus INT NULL,
    birth_rate DECIMAL(5,2) NULL,
    death_rate DECIMAL(5,2) NULL,
    gdp DECIMAL(15,2) NULL,
    per_capita_income DECIMAL(10,2) NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT uk_population_region_year UNIQUE (region_code, year),
    CONSTRAINT fk_population_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

EXEC sp_addextendedproperty 'MS_Description', '人口与社会经济数据表', 'SCHEMA', 'dbo', 'TABLE', 'population_data';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '年份', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'year';
EXEC sp_addextendedproperty 'MS_Description', '总人口', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'total_population';
EXEC sp_addextendedproperty 'MS_Description', '城镇人口', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'urban_population';
EXEC sp_addextendedproperty 'MS_Description', '农村人口', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'rural_population';
EXEC sp_addextendedproperty 'MS_Description', '0-14岁人口', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'age_0_14';
EXEC sp_addextendedproperty 'MS_Description', '15-64岁人口', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'age_15_64';
EXEC sp_addextendedproperty 'MS_Description', '65岁以上人口', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'age_65_plus';
EXEC sp_addextendedproperty 'MS_Description', '出生率', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'birth_rate';
EXEC sp_addextendedproperty 'MS_Description', '死亡率', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'death_rate';
EXEC sp_addextendedproperty 'MS_Description', 'GDP(亿元)', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'gdp';
EXEC sp_addextendedproperty 'MS_Description', '人均可支配收入(元)', 'SCHEMA', 'dbo', 'TABLE', 'population_data', 'COLUMN', 'per_capita_income';
GO

CREATE TRIGGER tr_population_data_updated ON population_data
AFTER UPDATE
AS
BEGIN
    UPDATE population_data
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 4. 医疗资源统计数据表
CREATE TABLE medical_resource_stats (
    id INT PRIMARY KEY IDENTITY(1,1),
    region_code VARCHAR(20) NOT NULL,
    year INT NOT NULL,
    hospital_count INT DEFAULT 0,
    bed_count INT DEFAULT 0,
    doctor_count INT DEFAULT 0,
    nurse_count INT DEFAULT 0,
    beds_per_1000 DECIMAL(6,2) NULL,
    doctors_per_1000 DECIMAL(6,2) NULL,
    nurses_per_1000 DECIMAL(6,2) NULL,
    institution_density DECIMAL(8,4) NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT uk_stats_region_year UNIQUE (region_code, year),
    CONSTRAINT fk_stats_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

EXEC sp_addextendedproperty 'MS_Description', '医疗资源统计数据表', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '年份', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'year';
EXEC sp_addextendedproperty 'MS_Description', '医院数量', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'hospital_count';
EXEC sp_addextendedproperty 'MS_Description', '床位总数', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'bed_count';
EXEC sp_addextendedproperty 'MS_Description', '医师总数', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'doctor_count';
EXEC sp_addextendedproperty 'MS_Description', '护士总数', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'nurse_count';
EXEC sp_addextendedproperty 'MS_Description', '每千人口床位数', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'beds_per_1000';
EXEC sp_addextendedproperty 'MS_Description', '每千人口医师数', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'doctors_per_1000';
EXEC sp_addextendedproperty 'MS_Description', '每千人口护士数', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'nurses_per_1000';
EXEC sp_addextendedproperty 'MS_Description', '机构密度(个/百平方公里)', 'SCHEMA', 'dbo', 'TABLE', 'medical_resource_stats', 'COLUMN', 'institution_density';
GO

CREATE TRIGGER tr_medical_resource_stats_updated ON medical_resource_stats
AFTER UPDATE
AS
BEGIN
    UPDATE medical_resource_stats
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 5. 公平性指标表
CREATE TABLE equity_indices (
    id INT PRIMARY KEY IDENTITY(1,1),
    region_code VARCHAR(20) NULL,
    year INT NOT NULL,
    gini_coefficient DECIMAL(5,4) NULL,
    theil_index DECIMAL(8,4) NULL,
    theil_between DECIMAL(8,4) NULL,
    theil_within DECIMAL(8,4) NULL,
    concentration_index DECIMAL(5,4) NULL,
    dissimilarity_index DECIMAL(5,4) NULL,
    moran_i DECIMAL(5,4) NULL,
    z_score DECIMAL(6,4) NULL,
    p_value DECIMAL(6,4) NULL,
    analysis_level VARCHAR(20) NULL CHECK (analysis_level IN ('national', 'province', 'city', 'county')),
    resource_type VARCHAR(20) NULL CHECK (resource_type IN ('beds', 'doctors', 'hospitals', 'nurses')),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT uk_equity_region_year_type UNIQUE (region_code, year, resource_type),
    CONSTRAINT fk_equity_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

CREATE INDEX idx_equity_year ON equity_indices(year);
CREATE INDEX idx_equity_resource_type ON equity_indices(resource_type);

EXEC sp_addextendedproperty 'MS_Description', '公平性指标表', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码(空表示全国)', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '年份', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'year';
EXEC sp_addextendedproperty 'MS_Description', '基尼系数', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'gini_coefficient';
EXEC sp_addextendedproperty 'MS_Description', '泰尔指数', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'theil_index';
EXEC sp_addextendedproperty 'MS_Description', '泰尔指数-区域间', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'theil_between';
EXEC sp_addextendedproperty 'MS_Description', '泰尔指数-区域内', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'theil_within';
EXEC sp_addextendedproperty 'MS_Description', '集中指数', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'concentration_index';
EXEC sp_addextendedproperty 'MS_Description', '差异指数', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'dissimilarity_index';
EXEC sp_addextendedproperty 'MS_Description', '莫兰指数', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'moran_i';
EXEC sp_addextendedproperty 'MS_Description', 'Z得分', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'z_score';
EXEC sp_addextendedproperty 'MS_Description', 'P值', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'p_value';
EXEC sp_addextendedproperty 'MS_Description', '分析级别', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'analysis_level';
EXEC sp_addextendedproperty 'MS_Description', '资源类型', 'SCHEMA', 'dbo', 'TABLE', 'equity_indices', 'COLUMN', 'resource_type';
GO

CREATE TRIGGER tr_equity_indices_updated ON equity_indices
AFTER UPDATE
AS
BEGIN
    UPDATE equity_indices
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 6. 可及性分析结果表
CREATE TABLE accessibility_results (
    id INT PRIMARY KEY IDENTITY(1,1),
    region_code VARCHAR(20) NOT NULL,
    year INT NOT NULL,
    analysis_type VARCHAR(20) NULL CHECK (analysis_type IN ('buffer', 'network', '2sfca', 'huff')),
    nearest_distance DECIMAL(8,2) NULL,
    nearest_time DECIMAL(6,2) NULL,
    access_index DECIMAL(8,4) NULL,
    buffer_5km_count INT NULL,
    buffer_15km_count INT NULL,
    buffer_30km_count INT NULL,
    is_medical_desert BIT DEFAULT 0,
    population_covered INT NULL,
    supply_demand_ratio DECIMAL(6,2) NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT uk_accessibility_region_year_type UNIQUE (region_code, year, analysis_type),
    CONSTRAINT fk_accessibility_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

CREATE INDEX idx_accessibility_medical_desert ON accessibility_results(is_medical_desert);
CREATE INDEX idx_accessibility_year ON accessibility_results(year);

EXEC sp_addextendedproperty 'MS_Description', '可及性分析结果表', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '年份', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'year';
EXEC sp_addextendedproperty 'MS_Description', '分析方法', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'analysis_type';
EXEC sp_addextendedproperty 'MS_Description', '最近医疗机构距离(km)', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'nearest_distance';
EXEC sp_addextendedproperty 'MS_Description', '最近医疗机构时间(分钟)', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'nearest_time';
EXEC sp_addextendedproperty 'MS_Description', '可及性指数', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'access_index';
EXEC sp_addextendedproperty 'MS_Description', '5km内机构数', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'buffer_5km_count';
EXEC sp_addextendedproperty 'MS_Description', '15km内机构数', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'buffer_15km_count';
EXEC sp_addextendedproperty 'MS_Description', '30km内机构数', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'buffer_30km_count';
EXEC sp_addextendedproperty 'MS_Description', '是否医疗荒漠', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'is_medical_desert';
EXEC sp_addextendedproperty 'MS_Description', '覆盖人口', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'population_covered';
EXEC sp_addextendedproperty 'MS_Description', '供需比', 'SCHEMA', 'dbo', 'TABLE', 'accessibility_results', 'COLUMN', 'supply_demand_ratio';
GO

CREATE TRIGGER tr_accessibility_results_updated ON accessibility_results
AFTER UPDATE
AS
BEGIN
    UPDATE accessibility_results
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 7. 路网数据表
CREATE TABLE road_network (
    id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(100) NULL,
    road_type VARCHAR(20) NULL CHECK (road_type IN ('highway', 'national', 'provincial', 'county', 'urban', 'rural')),
    start_lat DECIMAL(10,6) NULL,
    start_lng DECIMAL(10,6) NULL,
    end_lat DECIMAL(10,6) NULL,
    end_lng DECIMAL(10,6) NULL,
    distance DECIMAL(8,2) NULL,
    speed_limit INT NULL,
    estimated_time DECIMAL(6,2) NULL,
    geometry_geojson NVARCHAR(MAX) NULL,
    status TINYINT DEFAULT 1,
    created_at DATETIME2 DEFAULT GETDATE()
);

CREATE INDEX idx_road_network_type ON road_network(road_type);
CREATE INDEX idx_road_network_location ON road_network(start_lat, start_lng, end_lat, end_lng);

EXEC sp_addextendedproperty 'MS_Description', '路网数据表', 'SCHEMA', 'dbo', 'TABLE', 'road_network';
EXEC sp_addextendedproperty 'MS_Description', '道路名称', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'name';
EXEC sp_addextendedproperty 'MS_Description', '道路类型', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'road_type';
EXEC sp_addextendedproperty 'MS_Description', '起点纬度', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'start_lat';
EXEC sp_addextendedproperty 'MS_Description', '起点经度', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'start_lng';
EXEC sp_addextendedproperty 'MS_Description', '终点纬度', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'end_lat';
EXEC sp_addextendedproperty 'MS_Description', '终点经度', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'end_lng';
EXEC sp_addextendedproperty 'MS_Description', '距离(公里)', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'distance';
EXEC sp_addextendedproperty 'MS_Description', '限速(km/h)', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'speed_limit';
EXEC sp_addextendedproperty 'MS_Description', '预计通行时间(分钟)', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'estimated_time';
EXEC sp_addextendedproperty 'MS_Description', '路线GeoJSON', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'geometry_geojson';
EXEC sp_addextendedproperty 'MS_Description', '状态', 'SCHEMA', 'dbo', 'TABLE', 'road_network', 'COLUMN', 'status';
GO

-- 8. 空间分析结果表
CREATE TABLE spatial_analysis (
    id INT PRIMARY KEY IDENTITY(1,1),
    region_code VARCHAR(20) NULL,
    year INT NOT NULL,
    analysis_type VARCHAR(20) NULL CHECK (analysis_type IN ('hotspot', 'cluster', 'trend', 'kernel_density')),
    cluster_type VARCHAR(10) NULL CHECK (cluster_type IN ('HH', 'LL', 'HL', 'LH', 'NS')),
    gi_zscore DECIMAL(6,4) NULL,
    kernel_density_value DECIMAL(10,6) NULL,
    trend_slope DECIMAL(8,4) NULL,
    p_value DECIMAL(6,4) NULL,
    result_geojson NVARCHAR(MAX) NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT fk_spatial_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

CREATE INDEX idx_spatial_year ON spatial_analysis(year);
CREATE INDEX idx_spatial_analysis_type ON spatial_analysis(analysis_type);

EXEC sp_addextendedproperty 'MS_Description', '空间分析结果表', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '年份', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'year';
EXEC sp_addextendedproperty 'MS_Description', '分析类型', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'analysis_type';
EXEC sp_addextendedproperty 'MS_Description', '聚类类型:高-高/低-低/高-低/低-高/不显著', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'cluster_type';
EXEC sp_addextendedproperty 'MS_Description', 'Getis-Ord Gi* Z得分', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'gi_zscore';
EXEC sp_addextendedproperty 'MS_Description', '核密度值', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'kernel_density_value';
EXEC sp_addextendedproperty 'MS_Description', '趋势斜率', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'trend_slope';
EXEC sp_addextendedproperty 'MS_Description', 'P值', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'p_value';
EXEC sp_addextendedproperty 'MS_Description', '结果GeoJSON', 'SCHEMA', 'dbo', 'TABLE', 'spatial_analysis', 'COLUMN', 'result_geojson';
GO

CREATE TRIGGER tr_spatial_analysis_updated ON spatial_analysis
AFTER UPDATE
AS
BEGIN
    UPDATE spatial_analysis
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 9. 预测结果表
CREATE TABLE prediction_results (
    id INT PRIMARY KEY IDENTITY(1,1),
    region_code VARCHAR(20) NOT NULL,
    base_year INT NOT NULL,
    target_year INT NOT NULL,
    prediction_type VARCHAR(20) NULL CHECK (prediction_type IN ('resource', 'accessibility', 'population', 'demand_gap')),
    model_type VARCHAR(20) NULL CHECK (model_type IN ('arima', 'lstm', 'linear', 'exponential')),
    predicted_value DECIMAL(12,2) NULL,
    confidence_lower DECIMAL(12,2) NULL,
    confidence_upper DECIMAL(12,2) NULL,
    accuracy DECIMAL(5,4) NULL,
    scenario_params NVARCHAR(MAX) NULL,
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT uk_prediction_region_base_target_type UNIQUE (region_code, base_year, target_year, prediction_type),
    CONSTRAINT fk_prediction_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

CREATE INDEX idx_prediction_target_year ON prediction_results(target_year);

EXEC sp_addextendedproperty 'MS_Description', '预测结果表', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '基准年份', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'base_year';
EXEC sp_addextendedproperty 'MS_Description', '预测年份', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'target_year';
EXEC sp_addextendedproperty 'MS_Description', '预测类型', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'prediction_type';
EXEC sp_addextendedproperty 'MS_Description', '模型类型', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'model_type';
EXEC sp_addextendedproperty 'MS_Description', '预测值', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'predicted_value';
EXEC sp_addextendedproperty 'MS_Description', '置信区间下限', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'confidence_lower';
EXEC sp_addextendedproperty 'MS_Description', '置信区间上限', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'confidence_upper';
EXEC sp_addextendedproperty 'MS_Description', '模型准确率', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'accuracy';
EXEC sp_addextendedproperty 'MS_Description', '情景参数', 'SCHEMA', 'dbo', 'TABLE', 'prediction_results', 'COLUMN', 'scenario_params';
GO

CREATE TRIGGER tr_prediction_results_updated ON prediction_results
AFTER UPDATE
AS
BEGIN
    UPDATE prediction_results
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 10. 优化建议表
CREATE TABLE optimization_suggestions (
    id INT PRIMARY KEY IDENTITY(1,1),
    region_code VARCHAR(20) NOT NULL,
    suggestion_type VARCHAR(30) NULL CHECK (suggestion_type IN ('new_facility', 'upgrade', 'resource_reallocation', 'road_improvement')),
    priority INT DEFAULT 5,
    title NVARCHAR(200) NULL,
    description NVARCHAR(MAX) NULL,
    expected_beds INT NULL,
    expected_doctors INT NULL,
    estimated_cost DECIMAL(12,2) NULL,
    expected_improvement DECIMAL(5,2) NULL,
    lat DECIMAL(10,6) NULL,
    lng DECIMAL(10,6) NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'implemented', 'rejected')),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT fk_optimization_region FOREIGN KEY (region_code) REFERENCES regions(code)
);

CREATE INDEX idx_optimization_region ON optimization_suggestions(region_code);
CREATE INDEX idx_optimization_priority ON optimization_suggestions(priority);
CREATE INDEX idx_optimization_status ON optimization_suggestions(status);

EXEC sp_addextendedproperty 'MS_Description', '优化建议表', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions';
EXEC sp_addextendedproperty 'MS_Description', '行政区划代码', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'region_code';
EXEC sp_addextendedproperty 'MS_Description', '建议类型', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'suggestion_type';
EXEC sp_addextendedproperty 'MS_Description', '优先级1-10', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'priority';
EXEC sp_addextendedproperty 'MS_Description', '建议标题', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'title';
EXEC sp_addextendedproperty 'MS_Description', '详细描述', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'description';
EXEC sp_addextendedproperty 'MS_Description', '建议新增床位数', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'expected_beds';
EXEC sp_addextendedproperty 'MS_Description', '建议新增医师数', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'expected_doctors';
EXEC sp_addextendedproperty 'MS_Description', '预估成本(万元)', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'estimated_cost';
EXEC sp_addextendedproperty 'MS_Description', '预期改善率(%)', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'expected_improvement';
EXEC sp_addextendedproperty 'MS_Description', '建议位置纬度', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'lat';
EXEC sp_addextendedproperty 'MS_Description', '建议位置经度', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'lng';
EXEC sp_addextendedproperty 'MS_Description', '状态', 'SCHEMA', 'dbo', 'TABLE', 'optimization_suggestions', 'COLUMN', 'status';
GO

CREATE TRIGGER tr_optimization_suggestions_updated ON optimization_suggestions
AFTER UPDATE
AS
BEGIN
    UPDATE optimization_suggestions
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 11. 系统配置表
CREATE TABLE system_config (
    id INT PRIMARY KEY IDENTITY(1,1),
    config_key VARCHAR(50) UNIQUE NOT NULL,
    config_value NVARCHAR(MAX) NULL,
    description NVARCHAR(200) NULL,
    updated_at DATETIME2 DEFAULT GETDATE()
);

EXEC sp_addextendedproperty 'MS_Description', '系统配置表', 'SCHEMA', 'dbo', 'TABLE', 'system_config';
EXEC sp_addextendedproperty 'MS_Description', '配置键', 'SCHEMA', 'dbo', 'TABLE', 'system_config', 'COLUMN', 'config_key';
EXEC sp_addextendedproperty 'MS_Description', '配置值', 'SCHEMA', 'dbo', 'TABLE', 'system_config', 'COLUMN', 'config_value';
EXEC sp_addextendedproperty 'MS_Description', '描述', 'SCHEMA', 'dbo', 'TABLE', 'system_config', 'COLUMN', 'description';
GO

CREATE TRIGGER tr_system_config_updated ON system_config
AFTER UPDATE
AS
BEGIN
    UPDATE system_config
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

-- 12. 数据更新日志表
CREATE TABLE data_update_logs (
    id INT PRIMARY KEY IDENTITY(1,1),
    table_name VARCHAR(50) NULL,
    operation_type VARCHAR(20) NULL CHECK (operation_type IN ('insert', 'update', 'delete', 'import')),
    record_count INT NULL,
    operator NVARCHAR(50) NULL,
    details NVARCHAR(MAX) NULL,
    created_at DATETIME2 DEFAULT GETDATE()
);

CREATE INDEX idx_logs_table ON data_update_logs(table_name);
CREATE INDEX idx_logs_created ON data_update_logs(created_at);

EXEC sp_addextendedproperty 'MS_Description', '数据更新日志表', 'SCHEMA', 'dbo', 'TABLE', 'data_update_logs';
EXEC sp_addextendedproperty 'MS_Description', '表名', 'SCHEMA', 'dbo', 'TABLE', 'data_update_logs', 'COLUMN', 'table_name';
EXEC sp_addextendedproperty 'MS_Description', '操作类型', 'SCHEMA', 'dbo', 'TABLE', 'data_update_logs', 'COLUMN', 'operation_type';
EXEC sp_addextendedproperty 'MS_Description', '记录数', 'SCHEMA', 'dbo', 'TABLE', 'data_update_logs', 'COLUMN', 'record_count';
EXEC sp_addextendedproperty 'MS_Description', '操作人', 'SCHEMA', 'dbo', 'TABLE', 'data_update_logs', 'COLUMN', 'operator';
EXEC sp_addextendedproperty 'MS_Description', '详情', 'SCHEMA', 'dbo', 'TABLE', 'data_update_logs', 'COLUMN', 'details';
GO

-- 插入初始数据
INSERT INTO regions (code, name, parent_code, level, region_type) VALUES
('100000', '中国', NULL, 0, NULL),
('110000', '北京市', '100000', 1, 'east'),
('120000', '天津市', '100000', 1, 'east'),
('130000', '河北省', '100000', 1, 'east'),
('140000', '山西省', '100000', 1, 'central'),
('150000', '内蒙古自治区', '100000', 1, 'west'),
('210000', '辽宁省', '100000', 1, 'northeast'),
('220000', '吉林省', '100000', 1, 'northeast'),
('230000', '黑龙江省', '100000', 1, 'northeast'),
('310000', '上海市', '100000', 1, 'east'),
('320000', '江苏省', '100000', 1, 'east'),
('330000', '浙江省', '100000', 1, 'east'),
('340000', '安徽省', '100000', 1, 'central'),
('350000', '福建省', '100000', 1, 'east'),
('360000', '江西省', '100000', 1, 'central'),
('370000', '山东省', '100000', 1, 'east'),
('410000', '河南省', '100000', 1, 'central'),
('420000', '湖北省', '100000', 1, 'central'),
('430000', '湖南省', '100000', 1, 'central'),
('440000', '广东省', '100000', 1, 'east'),
('450000', '广西壮族自治区', '100000', 1, 'west'),
('460000', '海南省', '100000', 1, 'east'),
('500000', '重庆市', '100000', 1, 'west'),
('510000', '四川省', '100000', 1, 'west'),
('520000', '贵州省', '100000', 1, 'west'),
('530000', '云南省', '100000', 1, 'west'),
('540000', '西藏自治区', '100000', 1, 'west'),
('610000', '陕西省', '100000', 1, 'west'),
('620000', '甘肃省', '100000', 1, 'west'),
('630000', '青海省', '100000', 1, 'west'),
('640000', '宁夏回族自治区', '100000', 1, 'west'),
('650000', '新疆维吾尔自治区', '100000', 1, 'west');
GO

-- 插入系统配置
INSERT INTO system_config (config_key, config_value, description) VALUES
('data_version', '2024', '数据版本'),
('default_year', '2023', '默认显示年份'),
('accessibility_threshold_distance', '15', '可及性距离阈值(km)'),
('accessibility_threshold_time', '30', '可及性时间阈值(分钟)'),
('medical_desert_threshold', '0.3', '医疗荒漠判定阈值'),
('gini_warning_threshold', '0.4', '基尼系数预警阈值');
GO

PRINT '数据库初始化完成！';
GO
