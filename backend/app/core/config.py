from pydantic_settings import BaseSettings
from typing import Optional

class Settings(BaseSettings):
    PROJECT_NAME: str = "Medical Resources Platform"
    VERSION: str = "1.0.0"
    DESCRIPTION: str = "中国医疗资源公平性与可及性时空分析平台"
    
    DATABASE_URL: str = "mysql+pymysql://root:password@localhost:3306/medical_resources?charset=utf8mb4"
    
    REDIS_URL: str = "redis://localhost:6379/0"
    
    SECRET_KEY: str = "your-secret-key-here"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 30
    
    class Config:
        env_file = ".env"

settings = Settings()
