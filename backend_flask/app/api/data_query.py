from flask import Blueprint, jsonify, request
from app.extensions import db
from sqlalchemy import text

bp = Blueprint('data_query', __name__)

@bp.route('/institutions', methods=['GET'])
def query_institutions():
    """查询医疗机构"""
    try:
        region_code = request.args.get('region_code')
        level = request.args.get('level')
        year = request.args.get('year', type=int)
        keyword = request.args.get('keyword')
        page = request.args.get('page', 1, type=int)
        page_size = request.args.get('page_size', 20, type=int)
        
        # 构建查询条件
        conditions = ["1=1"]
        if region_code:
            conditions.append(f"m.region_code LIKE '{region_code}%'")
        if level:
            conditions.append(f"m.level = '{level}'")
        if year:
            conditions.append(f"m.data_year = {year}")
        if keyword:
            conditions.append(f"m.name LIKE '%{keyword}%'")
        
        where_clause = " AND ".join(conditions)
        
        # 查询总数
        count_sql = f"""
        SELECT COUNT(*) as total 
        FROM medical_institutions m
        WHERE {where_clause}
        """
        total = db.session.execute(text(count_sql)).scalar()
        
        # 查询数据
        offset = (page - 1) * page_size
        sql = f"""
        SELECT 
            m.id, m.name, r.name as region_name, m.level, m.type,
            m.beds, m.doctors, m.address, m.lat, m.lng
        FROM medical_institutions m
        JOIN regions r ON m.region_code = r.code
        WHERE {where_clause}
        ORDER BY m.id
        OFFSET {offset} ROWS FETCH NEXT {page_size} ROWS ONLY
        """
        
        results = db.session.execute(text(sql)).fetchall()
        
        data = [{
            'id': row.id,
            'name': row.name,
            'region_name': row.region_name,
            'level': row.level,
            'type': row.type,
            'beds': row.beds,
            'doctors': row.doctors,
            'address': row.address,
            'lat': float(row.lat) if row.lat else None,
            'lng': float(row.lng) if row.lng else None
        } for row in results]
        
        return jsonify({
            'total': total,
            'page': page,
            'page_size': page_size,
            'data': data
        })
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@bp.route('/resource-stats', methods=['GET'])
def query_resource_stats():
    """查询资源统计"""
    try:
        region_code = request.args.get('region_code')
        year = request.args.get('year', type=int)
        
        conditions = ["1=1"]
        if region_code:
            conditions.append(f"s.region_code LIKE '{region_code}%'")
        if year:
            conditions.append(f"s.year = {year}")
        
        where_clause = " AND ".join(conditions)
        
        sql = f"""
        SELECT 
            r.name as region_name,
            s.year,
            s.hospital_count,
            s.bed_count,
            s.doctor_count,
            s.beds_per_1000,
            s.doctors_per_1000
        FROM medical_resource_stats s
        JOIN regions r ON s.region_code = r.code
        WHERE {where_clause}
        ORDER BY s.year DESC, r.name
        """
        
        results = db.session.execute(text(sql)).fetchall()
        
        data = [{
            'region_name': row.region_name,
            'year': row.year,
            'hospital_count': row.hospital_count,
            'bed_count': row.bed_count,
            'doctor_count': row.doctor_count,
            'beds_per_1000': float(row.beds_per_1000) if row.beds_per_1000 else 0,
            'doctors_per_1000': float(row.doctors_per_1000) if row.doctors_per_1000 else 0
        } for row in results]
        
        return jsonify(data)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@bp.route('/regions', methods=['GET'])
def get_regions():
    """获取行政区划列表"""
    try:
        parent_code = request.args.get('parent_code')
        level = request.args.get('level', type=int)
        
        conditions = ["1=1"]
        if parent_code:
            conditions.append(f"parent_code = '{parent_code}'")
        if level:
            conditions.append(f"level = {level}")
        
        where_clause = " AND ".join(conditions)
        
        sql = f"""
        SELECT code, name, parent_code, level, region_type
        FROM regions
        WHERE {where_clause}
        ORDER BY code
        """
        
        results = db.session.execute(text(sql)).fetchall()
        
        data = [{
            'code': row.code,
            'name': row.name,
            'parent_code': row.parent_code,
            'level': row.level,
            'region_type': row.region_type
        } for row in results]
        
        return jsonify(data)
    except Exception as e:
        return jsonify({'error': str(e)}), 500
