import { createRouter, createWebHistory } from 'vue-router'
import Dashboard from '@/views/Dashboard/index.vue'
import DataQuery from '@/views/DataQuery/index.vue'
import MapVisualization from '@/views/MapVisualization/index.vue'
import SpatialAnalysis from '@/views/SpatialAnalysis/index.vue'
import EquityAssessment from '@/views/EquityAssessment/index.vue'
import Accessibility from '@/views/Accessibility/index.vue'
import Prediction from '@/views/Prediction/index.vue'
import Optimization from '@/views/Optimization/index.vue'

const routes = [
  {
    path: '/',
    redirect: '/dashboard'
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: Dashboard
  },
  {
    path: '/data-query',
    name: 'DataQuery',
    component: DataQuery
  },
  {
    path: '/map',
    name: 'MapVisualization',
    component: MapVisualization
  },
  {
    path: '/spatial',
    name: 'SpatialAnalysis',
    component: SpatialAnalysis
  },
  {
    path: '/equity',
    name: 'EquityAssessment',
    component: EquityAssessment
  },
  {
    path: '/accessibility',
    name: 'Accessibility',
    component: Accessibility
  },
  {
    path: '/prediction',
    name: 'Prediction',
    component: Prediction
  },
  {
    path: '/optimization',
    name: 'Optimization',
    component: Optimization
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
