from flask import Blueprint, jsonify, request
from app.extensions import db
from werkzeug.security import generate_password_hash, check_password_hash
from flask_jwt_extended import create_access_token, jwt_required, get_jwt_identity
from sqlalchemy import text

bp = Blueprint('auth', __name__)

@bp.route('/login', methods=['POST'])
def login():
    """用户登录"""
    try:
        data = request.get_json()
        username = data.get('username')
        password = data.get('password')
        
        if not username or not password:
            return jsonify({'error': '用户名和密码不能为空'}), 400
        
        # 查询用户
        sql = "SELECT id, username, password_hash FROM users WHERE username = :username"
        user = db.session.execute(text(sql), {'username': username}).fetchone()
        
        if not user:
            return jsonify({'error': '用户不存在'}), 401
        
        if not check_password_hash(user.password_hash, password):
            return jsonify({'error': '密码错误'}), 401
        
        # 生成JWT令牌
        access_token = create_access_token(identity=str(user.id))
        
        return jsonify({
            'access_token': access_token,
            'user': {
                'id': user.id,
                'username': user.username
            }
        })
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@bp.route('/register', methods=['POST'])
def register():
    """用户注册"""
    try:
        data = request.get_json()
        username = data.get('username')
        password = data.get('password')
        
        if not username or not password:
            return jsonify({'error': '用户名和密码不能为空'}), 400
        
        # 检查用户是否已存在
        check_sql = "SELECT id FROM users WHERE username = :username"
        existing = db.session.execute(text(check_sql), {'username': username}).fetchone()
        
        if existing:
            return jsonify({'error': '用户名已存在'}), 400
        
        # 创建新用户
        password_hash = generate_password_hash(password)
        insert_sql = """
        INSERT INTO users (username, password_hash, created_at)
        VALUES (:username, :password_hash, GETDATE())
        """
        db.session.execute(text(insert_sql), {
            'username': username,
            'password_hash': password_hash
        })
        db.session.commit()
        
        return jsonify({'message': '注册成功'}), 201
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': str(e)}), 500

@bp.route('/profile', methods=['GET'])
@jwt_required()
def get_profile():
    """获取用户信息"""
    try:
        user_id = get_jwt_identity()
        
        sql = """
        SELECT id, username, email, created_at
        FROM users
        WHERE id = :user_id
        """
        user = db.session.execute(text(sql), {'user_id': user_id}).fetchone()
        
        if not user:
            return jsonify({'error': '用户不存在'}), 404
        
        return jsonify({
            'id': user.id,
            'username': user.username,
            'email': user.email,
            'created_at': user.created_at.isoformat() if user.created_at else None
        })
    except Exception as e:
        return jsonify({'error': str(e)}), 500
