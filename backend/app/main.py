from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.core.config import settings
from app.api import dashboard, data_query, map_visualization, spatial_analysis, equity_assessment, accessibility, prediction, optimization

app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description=settings.DESCRIPTION
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(dashboard.router, prefix="/api/dashboard", tags=["Dashboard"])
app.include_router(data_query.router, prefix="/api/data", tags=["Data Query"])
app.include_router(map_visualization.router, prefix="/api/map", tags=["Map Visualization"])
app.include_router(spatial_analysis.router, prefix="/api/spatial", tags=["Spatial Analysis"])
app.include_router(equity_assessment.router, prefix="/api/equity", tags=["Equity Assessment"])
app.include_router(accessibility.router, prefix="/api/accessibility", tags=["Accessibility"])
app.include_router(prediction.router, prefix="/api/prediction", tags=["Prediction"])
app.include_router(optimization.router, prefix="/api/optimization", tags=["Optimization"])

@app.get("/")
def read_root():
    return {"message": "Welcome to Medical Resources Platform API"}

@app.get("/health")
def health_check():
    return {"status": "healthy"}
