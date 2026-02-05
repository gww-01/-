from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
import os
from dotenv import load_dotenv

load_dotenv()

# 获取数据库类型，默认为 sqlite
DB_TYPE = os.getenv("DB_TYPE", "sqlite").lower()

# 根据不同数据库类型设置连接字符串
if DB_TYPE == "sqlserver":
    # SQL Server 连接字符串
    DATABASE_URL = os.getenv(
        "DATABASE_URL",
        "mssql+pyodbc://sa:password@localhost:1433/medical_resources?driver=ODBC+Driver+17+for+SQL+Server"
    )
    # SQL Server 连接参数
    connect_args = {}
    pool_pre_ping = True
elif DB_TYPE == "mysql":
    # MySQL 连接字符串
    DATABASE_URL = os.getenv(
        "DATABASE_URL",
        "mysql+pymysql://root:password@localhost:3306/medical_resources?charset=utf8mb4"
    )
    connect_args = {}
    pool_pre_ping = True
else:
    # 默认使用 SQLite
    DATABASE_URL = os.getenv(
        "DATABASE_URL",
        "sqlite:///./medical_resources.db"
    )
    connect_args = {"check_same_thread": False}
    pool_pre_ping = True

engine = create_engine(
    DATABASE_URL, 
    connect_args=connect_args,
    pool_pre_ping=pool_pre_ping
)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
