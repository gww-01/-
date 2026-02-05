from flask import Blueprint, jsonify, request
from app.extensions import db
from sqlalchemy import text

bp = Blueprint('dashboard', __name__)

@bp.route('/stats', methods=['GET'])
def get_dashboard_stats():
    """获取仪表盘统计数据"""
    try:
        # 从SQL Server查询统计数据
        sql = """
        SELECT 
            SUM(hospital_count) as total_hospitals,
            SUM(bed_count) as total_beds,
            SUM(doctor_count) as total_doctors,
            AVG(CAST(beds_per_1000 as FLOAT)) as avg_beds_per_1000,
            AVG(CAST(doctors_per_1000 as FLOAT)) as avg_doctors_per_1000
        FROM medical_resource_stats 
        WHERE year = (SELECT MAX(year) FROM medical_resource_stats)
        """
        
        result = db.session.execute(text(sql)).fetchone()
        
        # 查询基尼系数
        gini_sql = """
        SELECT TOP 1 gini_coefficient 
        FROM equity_indices 
        WHERE region_code IS NULL 
        ORDER BY year DESC
        """
        gini_result = db.session.execute(text(gini_sql)).fetchone()
        
        # 查询医疗荒漠数量
        desert_sql = """
        SELECT COUNT(*) as desert_count 
        FROM accessibility_results 
        WHERE year = (SELECT MAX(year) FROM accessibility_results)
        AND is_medical_desert = 1
        """
        desert_result = db.session.execute(text(desert_sql)).fetchone()
        
        return jsonify({
            'total_hospitals': int(result.total_hospitals or 0),
            'total_beds': int(result.total_beds or 0),
            'total_doctors': int(result.total_doctors or 0),
            'avg_beds_per_1000': round(float(result.avg_beds_per_1000 or 0), 2),
            'avg_doctors_per_1000': round(float(result.avg_doctors_per_1000 or 0), 2),
            'gini_coefficient': round(float(gini_result.gini_coefficient or 0), 4) if gini_result else 0.0,
            'medical_desert_count': int(desert_result.desert_count or 0)
        })
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@bp.route('/trends', methods=['GET'])
def get_resource_trends():
    """获取资源趋势数据"""
    try:
        years = request.args.get('years', 5, type=int)
        
        sql = f"""
        SELECT 
            year,
            SUM(hospital_count) as hospital_count,
            SUM(bed_count) as bed_count,
            SUM(doctor_count) as doctor_count,
            AVG(CAST(beds_per_1000 as FLOAT)) as beds_per_1000,
            AVG(CAST(doctors_per_1000 as FLOAT)) as doctors_per_1000
        FROM medical_resource_stats
        WHERE year >= (SELECT MAX(year) - {years - 1} FROM medical_resource_stats)
        GROUP BY year
        ORDER BY year
        """
        
        results = db.session.execute(text(sql)).fetchall()
        
        data = [{
            'year': int(row.year),
            'hospital_count': int(row.hospital_count or 0),
            'bed_count': int(row.bed_count or 0),
            'doctor_count': int(row.doctor_count or 0),
            'beds_per_1000': round(float(row.beds_per_1000 or 0), 2),
            'doctors_per_1000': round(float(row.doctors_per_1000 or 0), 2)
        } for row in results]
        
        return jsonify(data)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@bp.route('/region-ranking', methods=['GET'])
def get_region_ranking():
    """获取区域排名"""
    try:
        metric = request.args.get('metric', 'doctors_per_1000')
        limit = request.args.get('limit', 10, type=int)
        
        sql = f"""
        SELECT TOP {limit}
            r.name as region_name,
            s.{metric} as value,
            s.year
        FROM medical_resource_stats s
        JOIN regions r ON s.region_code = r.code
        WHERE s.year = (SELECT MAX(year) FROM medical_resource_stats)
        ORDER BY s.{metric} DESC
        """
        
        results = db.session.execute(text(sql)).fetchall()
        
        data = [{
            'region_name': row.region_name,
            'value': float(row.value or 0),
            'year': int(row.year)
        } for row in results]
        
        return jsonify(data)
    except Exception as e:
        return jsonify({'error': str(e)}), 500
