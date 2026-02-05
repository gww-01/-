# 中国医疗资源公平性与可及性时空分析平台

## 项目简介

本项目是一个基于 Python FastAPI + Vue3 + MySQL 的医疗资源时空分析平台，用于动态监测、评估和可视化中国医疗资源在不同区域、不同时间上的分布公平性与服务可及性。

## 技术栈

### 后端
- **框架**: FastAPI (Python)
- **数据库**: MySQL 8.0+ / SQL Server 2019+ / SQLite
- **ORM**: SQLAlchemy
- **数据分析**: Pandas, NumPy, SciPy
- **空间分析**: GeoPandas, Shapely, NetworkX

### 前端
- **框架**: Vue 3 + TypeScript
- **UI组件库**: Element Plus
- **地图**: Leaflet
- **图表**: ECharts
- **状态管理**: Pinia

## 项目结构

```
medical-resource-system/
├── backend/                    # Python后端
│   ├── app/
│   │   ├── api/               # API路由
│   │   ├── models/            # 数据模型
│   │   ├── services/          # 业务逻辑
│   │   └── core/              # 核心配置
│   ├── requirements.txt
│   └── main.py
├── frontend/                   # Vue3前端
│   ├── src/
│   │   ├── views/             # 页面组件
│   │   ├── components/        # 公共组件
│   │   ├── api/               # API接口
│   │   └── router/            # 路由配置
│   ├── package.json
│   └── vite.config.js
├── database/                   # 数据库脚本
│   ├── schema.sql             # MySQL 版本
│   └── schema_sqlserver.sql   # SQL Server 版本
├── .env.example               # 环境变量配置示例
└── docs/                       # 文档
```

## 功能模块

1. **资源面板 (Dashboard)**: 关键指标展示、趋势分析、区域排名
2. **数据查询**: 医疗机构查询、资源统计、人口数据
3. **医疗制图**: 机构分布地图、可及性热力图、医疗荒漠识别
4. **时空分析**: 热点分析、趋势分析、核密度分析、空间自相关
5. **公平性评估**: 基尼系数、泰尔指数、洛伦兹曲线、莫兰指数
6. **可及性分析**: 缓冲区分析、网络分析、2SFCA方法
7. **预测演化**: 资源需求预测、供需缺口预测、情景模拟
8. **优化布局**: What-if分析、最优选址、优化建议

## 快速开始

### 1. 安装依赖

```bash
# 后端
cd backend
pip install -r requirements.txt

# 前端
cd frontend
npm install
```

### 2. 配置数据库

本项目支持三种数据库：**SQLite**（默认）、**MySQL**、**SQL Server**。通过环境变量 `DB_TYPE` 切换。

#### 方式一：SQLite（开发测试，零配置）

无需额外配置，直接使用默认的 SQLite 数据库：

```bash
# 无需创建数据库，自动生成本地文件
```

#### 方式二：MySQL

```bash
# 创建数据库
mysql -u root -p
CREATE DATABASE medical_resources CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# 导入表结构
mysql -u root -p medical_resources < database/schema.sql

# 配置环境变量
cp .env.example .env
# 编辑 .env 文件，设置 DB_TYPE=mysql 和 DATABASE_URL
```

#### 方式三：SQL Server（推荐用于生产环境）

**环境要求：**
- SQL Server 2019+
- ODBC Driver 17 for SQL Server

**配置步骤：**

1. **安装 ODBC 驱动**
   - 下载地址：https://docs.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server
   - 安装 ODBC Driver 17 for SQL Server

2. **创建数据库**
   ```sql
   -- 使用 SQL Server Management Studio 或 sqlcmd 执行
   CREATE DATABASE medical_resources COLLATE Chinese_PRC_CI_AS;
   ```

3. **导入表结构**
   ```bash
   # 使用 sqlcmd 命令行工具
   sqlcmd -S localhost -U sa -P your_password -d medical_resources -i database/schema_sqlserver.sql
   
   # 或者在 SQL Server Management Studio 中打开 schema_sqlserver.sql 并执行
   ```

4. **配置环境变量**
   ```bash
   # 复制配置文件模板
   cp .env.example .env
   
   # 编辑 .env 文件，配置如下：
   DB_TYPE=sqlserver
   DATABASE_URL=mssql+pyodbc://sa:your_password@localhost:1433/medical_resources?driver=ODBC+Driver+17+for+SQL+Server
   ```

**连接字符串说明：**
```
mssql+pyodbc://用户名:密码@服务器地址:端口/数据库名?driver=ODBC+Driver+17+for+SQL+Server
```

### 3. 启动服务

```bash
# 启动后端 (端口8000)
cd backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# 启动前端 (端口3000)
cd frontend
npm run dev
```

### 4. 访问系统

打开浏览器访问: http://localhost:3000

## 数据库切换说明

如需切换数据库类型，只需修改 `.env` 文件中的 `DB_TYPE` 变量：

```bash
# SQLite（默认）
DB_TYPE=sqlite

# MySQL
DB_TYPE=mysql

# SQL Server
DB_TYPE=sqlserver
```

**注意：** 切换数据库后需要重新导入对应的数据库脚本（schema.sql 或 schema_sqlserver.sql）。

## 核心功能说明

### 公平性评估指标

- **基尼系数**: 衡量资源在人口或地理面积上的分布均衡度
- **泰尔指数**: 可分解为区域间和区域内差异
- **莫兰指数**: 判断资源分布的空间集聚性
- **洛伦兹曲线**: 可视化资源分布不平等程度

### 可及性分析方法

- **缓冲区分析**: 基于距离的服务半径分析
- **网络分析**: 基于实际路网的通行时间计算
- **2SFCA**: 两步移动搜索法，精确测算空间可达性

### 预测模型

- **时间序列预测**: ARIMA模型
- **机器学习预测**: LSTM模型
- **情景模拟**: 基于政策干预的What-if分析

## 数据说明

### 主要数据表

- `regions`: 行政区划表
- `medical_institutions`: 医疗机构表
- `medical_resource_stats`: 医疗资源统计表
- `equity_indices`: 公平性指标表
- `accessibility_results`: 可及性分析结果表
- `prediction_results`: 预测结果表
- `optimization_suggestions`: 优化建议表

## 开发团队

中国医疗资源时空分析平台开发组

## 许可证

MIT License
