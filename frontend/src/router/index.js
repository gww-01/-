import { createRouter, createWebHistory } from 'vue-router'
import Dashboard from '@/views/Dashboard/index.vue'
import DataQuery from '@/views/DataQuery/index.vue'
import MapVisualization from '@/views/MapVisualization/index.vue'
import SpatialAnalysis from '@/views/SpatialAnalysis/index.vue'
import EquityAssessment from '@/views/EquityAssessment/index.vue'
import Accessibility from '@/views/Accessibility/index.vue'
import Prediction from '@/views/Prediction/index.vue'
import Optimization from '@/views/Optimization/index.vue'
import Profile from '@/views/Profile/index.vue'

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
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/Login/index.vue')
  },
  {
    path: '/profile',
    name: 'Profile',
    component: Profile
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
import { createRouter, createWebHistory } from 'vue-router'
// 导入你的5个页面组件（适配views目录）
import Dashboard from '../views/Dashboard.vue'
import DataQuery from '../views/DataQuery.vue'
import SpacetimeEvolution from '../views/SpacetimeEvolution.vue'
import AccessibilityAnalysis from '../views/AccessibilityAnalysis.vue'
import FairnessAnalysis from '../views/FairnessAnalysis.vue'

// 如果你原有路由有其他规则，保留即可，只加下面的
const routes = [
  // 原有路由（比如你的首页/登录页等）保留
  // ...

  // 新增5个分析页面路由
  { path: '/dashboard', name: 'Dashboard', component: Dashboard },
  { path: '/data-query', name: 'DataQuery', component: DataQuery },
  { path: '/spacetime-evolution', name: 'SpacetimeEvolution', component: SpacetimeEvolution },
  { path: '/accessibility-analysis', name: 'AccessibilityAnalysis', component: AccessibilityAnalysis },
  { path: '/fairness-analysis', name: 'FairnessAnalysis', component: FairnessAnalysis }
]

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL), // Vite环境变量，保持和你原有一致
  routes
})

export default router