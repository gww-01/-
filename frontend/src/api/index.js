import axios from 'axios'

const api = axios.create({
  baseURL: '/api',
  timeout: 10000
})

export const dashboardApi = {
  getStats: (params) => api.get('/dashboard/stats', { params }),
  getTrends: (params) => api.get('/dashboard/trends', { params }),
  getRanking: (params) => api.get('/dashboard/region-ranking', { params })
}

export const dataApi = {
  getInstitutions: (params) => api.get('/data/institutions', { params }),
  getResourceStats: (params) => api.get('/data/resource-stats', { params }),
  getPopulation: (params) => api.get('/data/population', { params }),
  getRegions: (params) => api.get('/data/regions', { params })
}

export const mapApi = {
  getInstitutions: (params) => api.get('/map/institutions', { params }),
  getHeatmap: (params) => api.get('/map/accessibility-heatmap', { params }),
  getIsochrones: (params) => api.get('/map/isochrones', { params }),
  getMedicalDeserts: (params) => api.get('/map/medical-deserts', { params })
}

export const spatialApi = {
  getHotspot: (params) => api.get('/spatial/hotspot-analysis', { params }),
  getTrend: (params) => api.get('/spatial/trend-analysis', { params }),
  getKernelDensity: (params) => api.get('/spatial/kernel-density', { params })
}

export const equityApi = {
  getGini: (params) => api.get('/equity/gini-coefficient', { params }),
  getTheil: (params) => api.get('/equity/theil-index', { params }),
  getMoran: (params) => api.get('/equity/moran-index', { params }),
  getSummary: (params) => api.get('/equity/equity-summary', { params })
}

export const accessibilityApi = {
  getBuffer: (params) => api.get('/accessibility/buffer-analysis', { params }),
  getNetwork: (params) => api.get('/accessibility/network-analysis', { params }),
  get2SFCA: (params) => api.get('/accessibility/2sfca-analysis', { params }),
  getSummary: (params) => api.get('/accessibility/accessibility-summary', { params })
}

export const predictionApi = {
  getResource: (params) => api.get('/prediction/resource-prediction', { params }),
  getDemandGap: (params) => api.get('/prediction/demand-gap-prediction', { params }),
  getAccessibility: (params) => api.get('/prediction/accessibility-prediction', { params })
}

export const optimizationApi = {
  getSuggestions: (params) => api.get('/optimization/suggestions', { params }),
  getWhatIf: (params) => api.get('/optimization/what-if-analysis', { params }),
  getOptimalLocations: (params) => api.get('/optimization/optimal-locations', { params })
}

export default api
