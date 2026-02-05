<template>
  <div class="equity-container">
    <h1 class="page-title">公平性评估</h1>
    
    <el-row :gutter="20">
      <el-col :span="8">
        <el-card class="summary-card">
          <template #header>
            <span>公平性指标概览</span>
          </template>
          
          <div class="metric-cards">
            <div class="metric-card" :class="getGiniClass">
              <div class="metric-title">基尼系数</div>
              <div class="metric-value">{{ summary.gini.toFixed(3) }}</div>
              <div class="metric-desc">{{ getGiniDesc }}</div>
            </div>
            
            <div class="metric-card">
              <div class="metric-title">泰尔指数</div>
              <div class="metric-value">{{ summary.theil.toFixed(4) }}</div>
              <div class="metric-desc">区域差异程度</div>
            </div>
            
            <div class="metric-card">
              <div class="metric-title">莫兰指数</div>
              <div class="metric-value">{{ summary.moran.toFixed(4) }}</div>
              <div class="metric-desc">{{ getMoranDesc }}</div>
            </div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="16">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>洛伦兹曲线</span>
              <el-radio-group v-model="resourceType" size="small">
                <el-radio-button label="doctors">医师</el-radio-button>
                <el-radio-button label="beds">床位</el-radio-button>
                <el-radio-button label="hospitals">医院</el-radio-button>
              </el-radio-group>
            </div>
          </template>
          
          <div ref="lorenzChart" class="chart-container"></div>
        </el-card>
      </el-col>
    </el-row>
    
    <el-row :gutter="20" class="second-row">
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>基尼系数对比</span>
          </template>
          
          <div ref="giniChart" class="chart-container"></div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>泰尔指数分解</span>
          </template>
          
          <div ref="theilChart" class="chart-container"></div>
          
          <div class="theil-explanation">
            <el-alert
              title="泰尔指数分解说明"
              type="info"
              :closable="false"
            >
              <p><strong>区域间差异:</strong> 东中西部、城乡之间的资源分布差异</p>
              <p><strong>区域内差异:</strong> 各区域内部的资源分布差异</p>
            </el-alert>
          </div>
        </el-card>
      </el-col>
    </el-row>
    
    <el-row :gutter="20" class="third-row">
      <el-col :span="24">
        <el-card>
          <template #header>
            <span>区域公平性排名</span>
          </template>
          
          <el-table :data="equityRanking" border stripe>
            <el-table-column type="index" label="排名" width="80" align="center" />
            <el-table-column prop="region_name" label="区域" min-width="150" />
            <el-table-column prop="gini_coefficient" label="基尼系数" width="120" align="right">
              <template #default="scope">
                <el-tag :type="getGiniTagType(scope.row.gini_coefficient)">
                  {{ scope.row.gini_coefficient.toFixed(3) }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="theil_index" label="泰尔指数" width="120" align="right" />
            <el-table-column prop="concentration_index" label="集中指数" width="120" align="right" />
            <el-table-column prop="dissimilarity_index" label="差异指数" width="120" align="right" />
            <el-table-column label="公平性评价" width="120" align="center">
              <template #default="scope">
                <el-tag :type="getEquityLevel(scope.row.gini_coefficient).type">
                  {{ getEquityLevel(scope.row.gini_coefficient).label }}
                </el-tag>
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import { equityApi } from '@/api'

const resourceType = ref('doctors')
const lorenzChart = ref(null)
const giniChart = ref(null)
const theilChart = ref(null)

const summary = ref({
  gini: 0.285,
  theil: 0.1256,
  moran: 0.4523
})

const equityRanking = ref([])

const getGiniClass = computed(() => {
  const gini = summary.value.gini
  if (gini < 0.3) return 'good'
  if (gini < 0.4) return 'warning'
  return 'danger'
})

const getGiniDesc = computed(() => {
  const gini = summary.value.gini
  if (gini < 0.3) return '相对公平'
  if (gini < 0.4) return '较为公平'
  return '差距较大'
})

const getMoranDesc = computed(() => {
  const moran = summary.value.moran
  if (moran > 0.3) return '空间集聚'
  if (moran < -0.3) return '空间分散'
  return '随机分布'
})

const getGiniTagType = (gini) => {
  if (gini < 0.3) return 'success'
  if (gini < 0.4) return 'warning'
  return 'danger'
}

const getEquityLevel = (gini) => {
  if (gini < 0.3) return { type: 'success', label: '优秀' }
  if (gini < 0.4) return { type: 'warning', label: '良好' }
  return { type: 'danger', label: '需改善' }
}

const initLorenzChart = () => {
  const chart = echarts.init(lorenzChart.value)
  
  const data = []
  for (let i = 0; i <= 100; i++) {
    data.push([i / 100, Math.pow(i / 100, 1.5)])
  }
  
  chart.setOption({
    tooltip: { trigger: 'axis' },
    legend: { data: ['洛伦兹曲线', '绝对平等线'], bottom: 0 },
    grid: { top: 30, bottom: 50 },
    xAxis: {
      type: 'value',
      name: '人口累积比例',
      min: 0,
      max: 1
    },
    yAxis: {
      type: 'value',
      name: '资源累积比例',
      min: 0,
      max: 1
    },
    series: [
      {
        name: '洛伦兹曲线',
        type: 'line',
        data,
        smooth: true,
        areaStyle: { opacity: 0.3 },
        lineStyle: { color: '#409EFF' }
      },
      {
        name: '绝对平等线',
        type: 'line',
        data: [[0, 0], [1, 1]],
        lineStyle: { color: '#F56C6C', type: 'dashed' },
        symbol: 'none'
      }
    ]
  })
}

const initGiniChart = async () => {
  try {
    const res = await equityApi.getGini({ year: 2023, resource_type: resourceType.value })
    const data = res.data.slice(0, 10)
    
    equityRanking.value = data
    
    const chart = echarts.init(giniChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      grid: { top: 30, bottom: 20, left: 100 },
      xAxis: { type: 'value', max: 0.6 },
      yAxis: {
        type: 'category',
        data: data.map(d => d.region_name).reverse()
      },
      series: [{
        type: 'bar',
        data: data.map(d => ({
          value: d.gini_coefficient,
          itemStyle: {
            color: d.gini_coefficient < 0.3 ? '#67C23A' : 
                   d.gini_coefficient < 0.4 ? '#E6A23C' : '#F56C6C'
          }
        })).reverse()
      }]
    })
  } catch (error) {
    console.error('加载基尼系数数据失败:', error)
  }
}

const initTheilChart = async () => {
  try {
    const res = await equityApi.getTheil({ year: 2023 })
    const data = res.data.slice(0, 8)
    
    const chart = echarts.init(theilChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      legend: { data: ['区域间差异', '区域内差异'], bottom: 0 },
      grid: { top: 30, bottom: 50 },
      xAxis: {
        type: 'category',
        data: data.map(d => d.region_name)
      },
      yAxis: { type: 'value', name: '泰尔指数' },
      series: [
        {
          name: '区域间差异',
          type: 'bar',
          stack: 'total',
          data: data.map(d => d.theil_between),
          itemStyle: { color: '#409EFF' }
        },
        {
          name: '区域内差异',
          type: 'bar',
          stack: 'total',
          data: data.map(d => d.theil_within),
          itemStyle: { color: '#67C23A' }
        }
      ]
    })
  } catch (error) {
    console.error('加载泰尔指数数据失败:', error)
  }
}

onMounted(() => {
  initLorenzChart()
  initGiniChart()
  initTheilChart()
})
</script>

<style scoped>
.equity-container {
  padding: 20px;
}

.page-title {
  margin-bottom: 20px;
  font-size: 24px;
  color: #303133;
}

.summary-card {
  height: 100%;
}

.metric-cards {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.metric-card {
  padding: 20px;
  border-radius: 8px;
  background: #f5f7fa;
  text-align: center;
}

.metric-card.good {
  background: #f0f9eb;
  border: 1px solid #b3e19d;
}

.metric-card.warning {
  background: #fdf6ec;
  border: 1px solid #f3d19e;
}

.metric-card.danger {
  background: #fef0f0;
  border: 1px solid #fab6b6;
}

.metric-title {
  font-size: 14px;
  color: #606266;
  margin-bottom: 10px;
}

.metric-value {
  font-size: 32px;
  font-weight: bold;
  color: #303133;
  margin-bottom: 5px;
}

.metric-desc {
  font-size: 12px;
  color: #909399;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.chart-container {
  height: 300px;
}

.second-row {
  margin-top: 20px;
}

.third-row {
  margin-top: 20px;
}

.theil-explanation {
  margin-top: 15px;
}

.theil-explanation p {
  margin: 5px 0;
}
</style>
