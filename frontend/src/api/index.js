// 纯前端模拟数据 - 无需后端数据库
const mockData = {
  // 仪表盘统计数据
  dashboardStats: {
    stats: {
      totalInstitutions: 35420,
      totalBeds: 945000,
      totalDoctors: 428000,
      medicalDeserts: 156
    },
    trends: {
      years: ['2019', '2020', '2021', '2022', '2023'],
      beds: [880, 895, 912, 928, 945],
      doctors: [386, 398, 410, 419, 428]
    },
    ranking: [
      { name: '北京市', value: 5.8 },
      { name: '上海市', value: 5.6 },
      { name: '浙江省', value: 4.9 },
      { name: '江苏省', value: 4.7 },
      { name: '广东省', value: 4.5 },
      { name: '山东省', value: 4.2 },
      { name: '福建省', value: 4.0 },
      { name: '辽宁省', value: 3.8 },
      { name: '天津市', value: 3.7 },
      { name: '河北省', value: 3.5 }
    ]
  },

  // 数据查询
  institutions: [
    {
      name: '北京协和医院',
      region_name: '北京市',
      level: '三级甲等',
      type: '综合医院',
      beds: 2000,
      doctors: 3500,
      address: '北京市东城区帅府园1号'
    },
    {
      name: '上海瑞金医院',
      region_name: '上海市',
      level: '三级甲等',
      type: '综合医院',
      beds: 1800,
      doctors: 2800,
      address: '上海市黄浦区瑞金二路197号'
    },
    {
      name: '四川大学华西医院',
      region_name: '四川省',
      level: '三级甲等',
      type: '综合医院',
      beds: 4300,
      doctors: 5200,
      address: '成都市武侯区国学巷37号'
    },
    {
      name: '中山大学附属第一医院',
      region_name: '广东省',
      level: '三级甲等',
      type: '综合医院',
      beds: 3200,
      doctors: 4100,
      address: '广州市越秀区中山二路58号'
    }
  ],

  resourceStats: [
    {
      region_name: '北京市',
      year: 2023,
      hospital_count: 650,
      bed_count: 125000,
      doctor_count: 85000,
      beds_per_1000: 5.8,
      doctors_per_1000: 3.9
    },
    {
      region_name: '上海市',
      year: 2023,
      hospital_count: 520,
      bed_count: 98000,
      doctor_count: 72000,
      beds_per_1000: 5.6,
      doctors_per_1000: 3.7
    },
    {
      region_name: '广东省',
      year: 2023,
      hospital_count: 1680,
      bed_count: 520000,
      doctor_count: 380000,
      beds_per_1000: 4.5,
      doctors_per_1000: 3.2
    }
  ],

  population: [
    {
      region_name: '北京市',
      year: 2023,
      total_population: 21840000,
      urban_population: 19160000,
      rural_population: 2680000,
      gdp: 43760
    },
    {
      region_name: '上海市',
      year: 2023,
      total_population: 24870000,
      urban_population: 22180000,
      rural_population: 2690000,
      gdp: 47218
    }
  ],

  // 地图数据
  mapInstitutions: [
    { name: '北京协和医院', lat: 39.9042, lng: 116.4074, level: '三级甲等', beds: 2000 },
    { name: '上海瑞金医院', lat: 31.2304, lng: 121.4737, level: '三级甲等', beds: 1800 },
    { name: '华西医院', lat: 30.5728, lng: 104.0668, level: '三级甲等', beds: 4300 },
    { name: '中山一院', lat: 23.1291, lng: 113.2644, level: '三级甲等', beds: 3200 }
  ],

  // 空间分析
  hotspotData: [
    { region: '北京市', score: 0.85, type: 'hotspot' },
    { region: '上海市', score: 0.82, type: 'hotspot' },
    { region: '西部地区', score: 0.35, type: 'coldspot' }
  ],

  // 公平性评估
  giniData: {
    gini_coefficient: 0.285,
    theil_index: 0.126,
    moran_i: 0.452
  },

  // 可及性分析
  accessibility: {
    buffer_coverage: 78.5,
    network_coverage: 65.2,
    sfca_score: 0.68
  },

  // 预测数据
  predictions: {
    resource_growth: [945, 968, 992, 1015, 1040],
    demand_gap: [15000, 12000, 9000, 6000, 3000],
    accessibility_trend: [0.68, 0.72, 0.75, 0.78, 0.82]
  },

  // 优化建议
  optimization: [
    { type: '新增机构', location: '西部地区', priority: '高', impact: '提升覆盖率15%' },
    { type: '扩建升级', location: '中部地区', priority: '中', impact: '增加床位2000张' },
    { type: '资源配置', location: '农村地区', priority: '高', impact: '医师缺口减少30%' }
  ]
}


// Dashboard API
export const dashboardApi = {
  getStats: async () => {
    await delay()
    return { data: mockData.dashboardStats.stats }
  },
  getTrends: async () => {
    await delay()
    return { data: mockData.dashboardStats.trends }
  },
  getRanking: async () => {
    await delay()
    return { data: mockData.dashboardStats.ranking }
  }
}

// Data Query API
export const dataApi = {
  getInstitutions: async () => {
    await delay()
    return { data: mockData.institutions }
  },
  getResourceStats: async () => {
    await delay()
    return { data: mockData.resourceStats }
  },
  getPopulation: async () => {
    await delay()
    return { data: mockData.population }
  },
  getRegions: async () => {
    await delay()
    return { 
      data: [
        { value: '11', label: '北京市' },
        { value: '12', label: '天津市' },
        { value: '31', label: '上海市' },
        { value: '44', label: '广东省' },
        { value: '51', label: '四川省' }
      ]
    }
  }
}

// Map API
export const mapApi = {
  getInstitutions: async () => {
    await delay()
    return { data: mockData.mapInstitutions }
  },
  getHeatmap: async () => {
    await delay()
    return { data: mockData.mapInstitutions }
  },
  getIsochrones: async () => {
    await delay()
    return { data: [] }
  },
  getMedicalDeserts: async () => {
    await delay()
    return { data: [{ lat: 35.0, lng: 95.0, name: '医疗荒漠区域1' }] }
  }
}

// Spatial Analysis API
export const spatialApi = {
  getHotspot: async () => {
    await delay()
    return { data: mockData.hotspotData }
  },
  getTrend: async () => {
    await delay()
    return { data: { years: ['2019', '2020', '2021', '2022', '2023'], values: [0.72, 0.74, 0.76, 0.78, 0.80] } }
  },
  getKernelDensity: async () => {
    await delay()
    return { data: [] }
  }
}

// Equity Assessment API
export const equityApi = {
  getGini: async () => {
    await delay()
    return { data: { value: mockData.giniData.gini_coefficient } }
  },
  getTheil: async () => {
    await delay()
    return { data: { value: mockData.giniData.theil_index } }
  },
  getMoran: async () => {
    await delay()
    return { data: { value: mockData.giniData.moran_i } }
  },
  getSummary: async () => {
    await delay()
    return { data: mockData.giniData }
  }
}

// Accessibility API
export const accessibilityApi = {
  getBuffer: async () => {
    await delay()
    return { data: { coverage: mockData.accessibility.buffer_coverage } }
  },
  getNetwork: async () => {
    await delay()
    return { data: { coverage: mockData.accessibility.network_coverage } }
  },
  get2SFCA: async () => {
    await delay()
    return { data: { score: mockData.accessibility.sfca_score } }
  },
  getSummary: async () => {
    await delay()
    return { data: mockData.accessibility }
  }
}

// Prediction API
export const predictionApi = {
  getResource: async () => {
    await delay()
    return { data: { years: ['2024', '2025', '2026', '2027', '2028'], values: mockData.predictions.resource_growth } }
  },
  getDemandGap: async () => {
    await delay()
    return { data: { years: ['2024', '2025', '2026', '2027', '2028'], values: mockData.predictions.demand_gap } }
  },
  getAccessibility: async () => {
    await delay()
    return { data: { years: ['2024', '2025', '2026', '2027', '2028'], values: mockData.predictions.accessibility_trend } }
  }
}

// Optimization API
export const optimizationApi = {
  getSuggestions: async () => {
    await delay()
    return { data: mockData.optimization }
  },
  getWhatIf: async () => {
    await delay()
    return { data: { before: 0.68, after: 0.82 } }
  },
  getOptimalLocations: async () => {
    await delay()
    return { data: [{ lat: 34.0, lng: 108.0, name: '建议位置1' }] }
  }
}

import axios from 'axios'

const api = axios.create({
  baseURL: '/api',
  timeout: 5000
})

// 时空分析接口
export const getSpatialAnalysisData = (params) => {
  return api.get('/spatial-analysis', { params })
}

// 可及性分析接口
export const getAccessibilityData = (params) => {
  return api.get('/accessibility', { params })
}

// 公平性评估接口
export const getEquityData = (params) => {
  return api.get('/equity-assessment', { params })
}

export default api