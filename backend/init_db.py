# 数据库初始化脚本
from sqlalchemy import create_engine, text
from app.core.database import Base, engine
from app.models.models import *

def init_database():
    print("正在创建数据库表...")
    
    # 创建所有表
    Base.metadata.create_all(bind=engine)
    
    print("数据库表创建完成！")
    
    # 插入初始数据
    from sqlalchemy.orm import Session
    
    db = Session(bind=engine)
    
    try:
        # 检查是否已有数据
        existing = db.query(Region).first()
        if existing:
            print("数据已存在，跳过初始化")
            return
        
        print("正在插入初始数据...")
        
        # 插入省份数据
        provinces = [
            ('100000', '中国', None, 0, None),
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
            ('650000', '新疆维吾尔自治区', '100000', 1, 'west'),
        ]
        
        for code, name, parent, level, region_type in provinces:
            region = Region(
                code=code,
                name=name,
                parent_code=parent,
                level=level,
                region_type=region_type,
                population=10000000,
                area=10000.00,
                center_lat=35.8617,
                center_lng=104.1954
            )
            db.add(region)
        
        db.commit()
        print("省份数据插入完成！")
        
        # 插入示例医疗资源统计数据
        for year in [2020, 2021, 2022, 2023]:
            for code, name, parent, level, region_type in provinces[1:]:  # 跳过全国
                stats = MedicalResourceStats(
                    region_code=code,
                    year=year,
                    hospital_count=500 + (hash(code) % 1000),
                    bed_count=50000 + (hash(code) % 50000),
                    doctor_count=10000 + (hash(code) % 20000),
                    nurse_count=15000 + (hash(code) % 30000),
                    beds_per_1000=5.0 + (hash(code) % 10) / 10,
                    doctors_per_1000=2.0 + (hash(code) % 5) / 10,
                    nurses_per_1000=3.0 + (hash(code) % 5) / 10,
                    institution_density=0.5 + (hash(code) % 10) / 10
                )
                db.add(stats)
        
        db.commit()
        print("医疗资源统计数据插入完成！")
        
        # 插入示例公平性指标数据
        for year in [2020, 2021, 2022, 2023]:
            for resource_type in ['beds', 'doctors', 'hospitals', 'nurses']:
                equity = EquityIndex(
                    region_code=None,  # 全国级别
                    year=year,
                    gini_coefficient=0.25 + (hash(str(year) + resource_type) % 20) / 100,
                    theil_index=0.1 + (hash(str(year) + resource_type) % 10) / 100,
                    theil_between=0.05 + (hash(str(year) + resource_type) % 5) / 100,
                    theil_within=0.05 + (hash(str(year) + resource_type) % 5) / 100,
                    concentration_index=0.1 + (hash(str(year) + resource_type) % 10) / 100,
                    dissimilarity_index=0.15 + (hash(str(year) + resource_type) % 15) / 100,
                    moran_i=0.3 + (hash(str(year) + resource_type) % 20) / 100,
                    z_score=2.0 + (hash(str(year) + resource_type) % 10) / 10,
                    p_value=0.01 + (hash(str(year) + resource_type) % 5) / 1000,
                    analysis_level='national',
                    resource_type=resource_type
                )
                db.add(equity)
        
        db.commit()
        print("公平性指标数据插入完成！")
        
        # 插入示例可及性数据
        for year in [2020, 2021, 2022, 2023]:
            for code, name, parent, level, region_type in provinces[1:]:
                for analysis_type in ['buffer', 'network', '2sfca']:
                    access = AccessibilityResult(
                        region_code=code,
                        year=year,
                        analysis_type=analysis_type,
                        nearest_distance=5.0 + (hash(code + str(year)) % 20),
                        nearest_time=15.0 + (hash(code + str(year)) % 30),
                        access_index=0.5 + (hash(code + str(year)) % 50) / 100,
                        buffer_5km_count=10 + (hash(code + str(year)) % 50),
                        buffer_15km_count=50 + (hash(code + str(year)) % 100),
                        buffer_30km_count=100 + (hash(code + str(year)) % 200),
                        is_medical_desert=(hash(code + str(year)) % 10) == 0,
                        population_covered=1000000 + (hash(code + str(year)) % 5000000),
                        supply_demand_ratio=0.8 + (hash(code + str(year)) % 40) / 100
                    )
                    db.add(access)
        
        db.commit()
        print("可及性数据插入完成！")
        
        print("数据库初始化完成！")
        
    except Exception as e:
        print(f"初始化数据时出错: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    init_database()
