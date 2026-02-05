-- 中国医疗资源公平性与可及性时空分析平台数据库结构
-- MySQL 8.0+

-- 创建数据库
CREATE DATABASE IF NOT EXISTS medical_resources CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE medical_resources;

-- 1. 行政区划表
CREATE TABLE regions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(20) UNIQUE NOT NULL COMMENT '行政区划代码',
    name VARCHAR(100) NOT NULL COMMENT '名称',
    parent_code VARCHAR(20) COMMENT '父级代码',
    level TINYINT COMMENT '级别:1省/2市/3区县/4街道',
    region_type ENUM('east', 'central', 'west', 'northeast') COMMENT '区域类型:东/中/西/东北',
    urban_rural ENUM('urban', 'rural') COMMENT '城乡分类',
    population INT COMMENT '人口数',
    area DECIMAL(10,2) COMMENT '面积(平方公里)',
    center_lat DECIMAL(10,6) COMMENT '中心纬度',
    center_lng DECIMAL(10,6) COMMENT '中心经度',
    boundary_geojson TEXT COMMENT '边界GeoJSON',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_parent (parent_code),
    INDEX idx_level (level),
    INDEX idx_region_type (region_type)
) ENGINE=InnoDB COMMENT='行政区划表';

-- 2. 医疗机构表
CREATE TABLE medical_institutions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL COMMENT '机构名称',
    code VARCHAR(50) UNIQUE COMMENT '机构代码',
    region_code VARCHAR(20) COMMENT '所属行政区划',
    level ENUM('三级甲等', '三级乙等', '二级甲等', '二级乙等', '一级', '未定级', '基层') COMMENT '医院等级',
    type ENUM('综合医院', '专科医院', '中医院', '妇幼保健院', '社区卫生服务中心', '乡镇卫生院', '村卫生室', '诊所') COMMENT '机构类型',
    category ENUM('public', 'private') COMMENT '公立/民营',
    address VARCHAR(300) COMMENT '地址',
    lat DECIMAL(10,6) COMMENT '纬度',
    lng DECIMAL(10,6) COMMENT '经度',
    beds INT COMMENT '床位数',
    doctors INT COMMENT '医师数',
    nurses INT COMMENT '护士数',
    departments TEXT COMMENT '科室信息JSON',
    is_medical_insurance BOOLEAN DEFAULT TRUE COMMENT '是否医保定点',
    phone VARCHAR(50) COMMENT '联系电话',
    status TINYINT DEFAULT 1 COMMENT '状态:1正常/0停用',
    data_year INT COMMENT '数据年份',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_region (region_code),
    INDEX idx_level (level),
    INDEX idx_type (type),
    INDEX idx_location (lat, lng),
    INDEX idx_year (data_year),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='医疗机构表';

-- 3. 人口数据表
CREATE TABLE population_data (
    id INT PRIMARY KEY AUTO_INCREMENT,
    region_code VARCHAR(20) NOT NULL COMMENT '行政区划代码',
    year INT NOT NULL COMMENT '年份',
    total_population INT COMMENT '总人口',
    urban_population INT COMMENT '城镇人口',
    rural_population INT COMMENT '农村人口',
    age_0_14 INT COMMENT '0-14岁人口',
    age_15_64 INT COMMENT '15-64岁人口',
    age_65_plus INT COMMENT '65岁以上人口',
    birth_rate DECIMAL(5,2) COMMENT '出生率',
    death_rate DECIMAL(5,2) COMMENT '死亡率',
    gdp DECIMAL(15,2) COMMENT 'GDP(亿元)',
    per_capita_income DECIMAL(10,2) COMMENT '人均可支配收入(元)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_region_year (region_code, year),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='人口与社会经济数据表';

-- 4. 医疗资源统计数据表
CREATE TABLE medical_resource_stats (
    id INT PRIMARY KEY AUTO_INCREMENT,
    region_code VARCHAR(20) NOT NULL COMMENT '行政区划代码',
    year INT NOT NULL COMMENT '年份',
    hospital_count INT DEFAULT 0 COMMENT '医院数量',
    bed_count INT DEFAULT 0 COMMENT '床位总数',
    doctor_count INT DEFAULT 0 COMMENT '医师总数',
    nurse_count INT DEFAULT 0 COMMENT '护士总数',
    beds_per_1000 DECIMAL(6,2) COMMENT '每千人口床位数',
    doctors_per_1000 DECIMAL(6,2) COMMENT '每千人口医师数',
    nurses_per_1000 DECIMAL(6,2) COMMENT '每千人口护士数',
    institution_density DECIMAL(8,4) COMMENT '机构密度(个/百平方公里)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_region_year (region_code, year),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='医疗资源统计数据表';

-- 5. 公平性指标表
CREATE TABLE equity_indices (
    id INT PRIMARY KEY AUTO_INCREMENT,
    region_code VARCHAR(20) COMMENT '行政区划代码(空表示全国)',
    year INT NOT NULL COMMENT '年份',
    gini_coefficient DECIMAL(5,4) COMMENT '基尼系数',
    theil_index DECIMAL(8,4) COMMENT '泰尔指数',
    theil_between DECIMAL(8,4) COMMENT '泰尔指数-区域间',
    theil_within DECIMAL(8,4) COMMENT '泰尔指数-区域内',
    concentration_index DECIMAL(5,4) COMMENT '集中指数',
    dissimilarity_index DECIMAL(5,4) COMMENT '差异指数',
    moran_i DECIMAL(5,4) COMMENT '莫兰指数',
    z_score DECIMAL(6,4) COMMENT 'Z得分',
    p_value DECIMAL(6,4) COMMENT 'P值',
    analysis_level ENUM('national', 'province', 'city', 'county') COMMENT '分析级别',
    resource_type ENUM('beds', 'doctors', 'hospitals', 'nurses') COMMENT '资源类型',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_region_year_type (region_code, year, resource_type),
    INDEX idx_year (year),
    INDEX idx_resource_type (resource_type),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='公平性指标表';

-- 6. 可及性分析结果表
CREATE TABLE accessibility_results (
    id INT PRIMARY KEY AUTO_INCREMENT,
    region_code VARCHAR(20) NOT NULL COMMENT '行政区划代码',
    year INT NOT NULL COMMENT '年份',
    analysis_type ENUM('buffer', 'network', '2sfca', 'huff') COMMENT '分析方法',
    nearest_distance DECIMAL(8,2) COMMENT '最近医疗机构距离(km)',
    nearest_time DECIMAL(6,2) COMMENT '最近医疗机构时间(分钟)',
    access_index DECIMAL(8,4) COMMENT '可及性指数',
    buffer_5km_count INT COMMENT '5km内机构数',
    buffer_15km_count INT COMMENT '15km内机构数',
    buffer_30km_count INT COMMENT '30km内机构数',
    is_medical_desert BOOLEAN DEFAULT FALSE COMMENT '是否医疗荒漠',
    population_covered INT COMMENT '覆盖人口',
    supply_demand_ratio DECIMAL(6,2) COMMENT '供需比',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_region_year_type (region_code, year, analysis_type),
    INDEX idx_medical_desert (is_medical_desert),
    INDEX idx_year (year),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='可及性分析结果表';

-- 7. 路网数据表
CREATE TABLE road_network (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) COMMENT '道路名称',
    road_type ENUM('highway', 'national', 'provincial', 'county', 'urban', 'rural') COMMENT '道路类型',
    start_lat DECIMAL(10,6) COMMENT '起点纬度',
    start_lng DECIMAL(10,6) COMMENT '起点经度',
    end_lat DECIMAL(10,6) COMMENT '终点纬度',
    end_lng DECIMAL(10,6) COMMENT '终点经度',
    distance DECIMAL(8,2) COMMENT '距离(公里)',
    speed_limit INT COMMENT '限速(km/h)',
    estimated_time DECIMAL(6,2) COMMENT '预计通行时间(分钟)',
    geometry_geojson TEXT COMMENT '路线GeoJSON',
    status TINYINT DEFAULT 1 COMMENT '状态',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_road_type (road_type),
    INDEX idx_location (start_lat, start_lng, end_lat, end_lng)
) ENGINE=InnoDB COMMENT='路网数据表';

-- 8. 空间分析结果表
CREATE TABLE spatial_analysis (
    id INT PRIMARY KEY AUTO_INCREMENT,
    region_code VARCHAR(20) COMMENT '行政区划代码',
    year INT NOT NULL COMMENT '年份',
    analysis_type ENUM('hotspot', 'cluster', 'trend', 'kernel_density') COMMENT '分析类型',
    cluster_type ENUM('HH', 'LL', 'HL', 'LH', 'NS') COMMENT '聚类类型:高-高/低-低/高-低/低-高/不显著',
    gi_zscore DECIMAL(6,4) COMMENT 'Getis-Ord Gi* Z得分',
    kernel_density_value DECIMAL(10,6) COMMENT '核密度值',
    trend_slope DECIMAL(8,4) COMMENT '趋势斜率',
    p_value DECIMAL(6,4) COMMENT 'P值',
    result_geojson TEXT COMMENT '结果GeoJSON',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_year (year),
    INDEX idx_analysis_type (analysis_type),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='空间分析结果表';

-- 9. 预测结果表
CREATE TABLE prediction_results (
    id INT PRIMARY KEY AUTO_INCREMENT,
    region_code VARCHAR(20) NOT NULL COMMENT '行政区划代码',
    base_year INT NOT NULL COMMENT '基准年份',
    target_year INT NOT NULL COMMENT '预测年份',
    prediction_type ENUM('resource', 'accessibility', 'population', 'demand_gap') COMMENT '预测类型',
    model_type ENUM('arima', 'lstm', 'linear', 'exponential') COMMENT '模型类型',
    predicted_value DECIMAL(12,2) COMMENT '预测值',
    confidence_lower DECIMAL(12,2) COMMENT '置信区间下限',
    confidence_upper DECIMAL(12,2) COMMENT '置信区间上限',
    accuracy DECIMAL(5,4) COMMENT '模型准确率',
    scenario_params JSON COMMENT '情景参数',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_region_base_target_type (region_code, base_year, target_year, prediction_type),
    INDEX idx_target_year (target_year),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='预测结果表';

-- 10. 优化建议表
CREATE TABLE optimization_suggestions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    region_code VARCHAR(20) NOT NULL COMMENT '行政区划代码',
    suggestion_type ENUM('new_facility', 'upgrade', 'resource_reallocation', 'road_improvement') COMMENT '建议类型',
    priority INT DEFAULT 5 COMMENT '优先级1-10',
    title VARCHAR(200) COMMENT '建议标题',
    description TEXT COMMENT '详细描述',
    expected_beds INT COMMENT '建议新增床位数',
    expected_doctors INT COMMENT '建议新增医师数',
    estimated_cost DECIMAL(12,2) COMMENT '预估成本(万元)',
    expected_improvement DECIMAL(5,2) COMMENT '预期改善率(%)',
    lat DECIMAL(10,6) COMMENT '建议位置纬度',
    lng DECIMAL(10,6) COMMENT '建议位置经度',
    status ENUM('pending', 'approved', 'implemented', 'rejected') DEFAULT 'pending' COMMENT '状态',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_region (region_code),
    INDEX idx_priority (priority),
    INDEX idx_status (status),
    FOREIGN KEY (region_code) REFERENCES regions(code)
) ENGINE=InnoDB COMMENT='优化建议表';

-- 11. 系统配置表
CREATE TABLE system_config (
    id INT PRIMARY KEY AUTO_INCREMENT,
    config_key VARCHAR(50) UNIQUE NOT NULL COMMENT '配置键',
    config_value TEXT COMMENT '配置值',
    description VARCHAR(200) COMMENT '描述',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB COMMENT='系统配置表';

-- 12. 数据更新日志表
CREATE TABLE data_update_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    table_name VARCHAR(50) COMMENT '表名',
    operation_type ENUM('insert', 'update', 'delete', 'import') COMMENT '操作类型',
    record_count INT COMMENT '记录数',
    operator VARCHAR(50) COMMENT '操作人',
    details TEXT COMMENT '详情',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_table (table_name),
    INDEX idx_created (created_at)
) ENGINE=InnoDB COMMENT='数据更新日志表';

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

-- 插入系统配置
INSERT INTO system_config (config_key, config_value, description) VALUES
('data_version', '2024', '数据版本'),
('default_year', '2023', '默认显示年份'),
('accessibility_threshold_distance', '15', '可及性距离阈值(km)'),
('accessibility_threshold_time', '30', '可及性时间阈值(分钟)'),
('medical_desert_threshold', '0.3', '医疗荒漠判定阈值'),
('gini_warning_threshold', '0.4', '基尼系数预警阈值');
