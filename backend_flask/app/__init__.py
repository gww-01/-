from flask import Flask, jsonify
from app.config import config
from app.extensions import db, migrate, jwt, cors

def create_app(config_name='default'):
    app = Flask(__name__)
    app.config.from_object(config[config_name])
    
    # 初始化扩展
    db.init_app(app)
    migrate.init_app(app, db)
    jwt.init_app(app)
    cors.init_app(app, resources={r"/api/*": {"origins": "*"}})
    
    # 注册蓝图
    from app.api import dashboard, data_query, auth
    app.register_blueprint(dashboard.bp, url_prefix='/api/dashboard')
    app.register_blueprint(data_query.bp, url_prefix='/api/data')
    app.register_blueprint(auth.bp, url_prefix='/api/auth')
    
    # 健康检查
    @app.route('/health')
    def health_check():
        return jsonify({'status': 'healthy', 'service': 'flask-backend'})
    
    @app.route('/')
    def index():
        return jsonify({
            'message': 'Welcome to Medical Resources Platform API (Flask)',
            'version': '2.0.0'
        })
    
    # 注册Swagger文档（在蓝图注册之后）
    try:
        from flasgger import Swagger
        swagger_config = {
            "headers": [],
            "specs": [
                {
                    "endpoint": "apispec_1",
                    "route": "/apispec_1.json",
                    "rule_filter": lambda rule: True,
                    "model_filter": lambda tag: True,
                }
            ],
            "static_url_path": "/flasgger_static",
            "swagger_ui": True,
            "specs_route": "/docs"
        }
        swagger_template = {
            "swagger": "2.0",
            "info": {
                "title": "Medical Resources Platform API",
                "description": "医疗资源公平性与可及性时空分析平台 - Flask后端",
                "version": "2.0.0"
            },
            "basePath": "/",
            "schemes": ["http"]
        }
        Swagger(app, config=swagger_config, template=swagger_template)
    except ImportError:
        print("Flasgger not installed, skipping Swagger documentation")
    
    return app
