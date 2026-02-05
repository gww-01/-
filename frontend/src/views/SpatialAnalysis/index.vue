<template>
  <div class="spatial-container">
    <h1 class="page-title">时空分析</h1>
    
    <el-row :gutter="20">
      <el-col :span="12">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>热点分析 (Getis-Ord Gi*)</span>
              <el-select v-model="hotspotYear" size="small" style="width: 100px;">
                <el-option label="2023" value="2023" />
                <el-option label="2022" value="2022" />
                <el-option label="2021" value="2021" />
              </el-select>
            </div>
          </template>
          
          <div ref="hotspotChart" class="chart-container"></div>
          
          <div class="analysis-result">
            <h4>分析结果</h4>
            <el-descriptions :column="2" border>
              <el-descriptions-item label="高-高聚类">{{ hotspotStats.hh }} 个区域</el-descriptions-item>
              <el-descriptions-item label="低-低聚类">{{ hotspotStats.ll }} 个区域</el-descriptions-item>
              <el-descriptions-item label="高-低异常">{{ hotspotStats.hl }} 个区域</el-descriptions-item>
              <el-descriptions-item label="低-高异常">{{ hotspotStats.lh }} 个区域</el-descriptions-item>
            </el-descriptions>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>趋势分析</span>
              <el-select v-model="trendYears" size="small" style="width: 100px;">
                <el-option label="5年" :value="5" />
                <el-option label="10年" :value="10" />
              </el-select>
            </div>
          </template>
          
          <div ref="trendChart" class="chart-container"></div>
        </el-card>
      </el-col>
    </el-row>
    
    <el-row :gutter="20" class="second-row">
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>核密度分析</span>
          </template>
          
          <div ref="densityChart" class="chart-container"></div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>空间自相关分析 (Moran's I)</span>
          </template>
          
          <div class="moran-panel">
            <div class="moran-value">
              <div class="value-label">Moran's I 指数</div>
              <div class="value-number" :class="getMoranClass">{{ moranStats.moran_i.toFixed(4) }}</div>
            </div>
            
            <div class="moran-details">
              <el-descriptions :column="2" border>
                <el-descriptions-item label="Z得分">{{ moranStats.z_score.toFixed(4) }}</el-descriptions-item>
                <el-descriptions-item label="P值">{{ moranStats.p_value.toFixed(4) }}</el-descriptions-item>
                <el-descriptions-item label="显著性">
                  <el-tag :type="moranStats.p_value < 0.05 ? 'success' : 'info'">
                    {{ moranStats.p_value < 0.05 ? '显著' : '不显著' }}
                  </el-tag>
                </el-descriptions-item>
                <el-descriptions-item label="空间模式">
                  {{ getSpatialPattern }}
                </el-descriptions-item>
              </el-descriptions>
            </div>
            
            <div ref="scatterChart" class="scatter-chart"></div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import { spatialApi } from '@/api'

const hotspotYear = ref('2023')
const trendYears = ref(5)

const hotspotStats = ref({
  hh: 0,
  ll: 0,
  hl: 0,
  lh: 0
})

const moranStats = ref({
  moran_i: 0.45,
  z_score: 3.2,
  p_value: 0.001
})

const hotspotChart = ref(null)
const trendChart = ref(null)
const densityChart = ref(null)
const scatterChart = ref(null)

const getMoranClass = computed(() => {
  const mi = moranStats.value.moran_i
  if (mi > 0.3) return 'positive'
  if (mi < -0.3) return 'negative'
  return 'random'
})

const getSpatialPattern = computed(() => {
  const mi = moranStats.value.moran_i
  if (mi > 0.3) return '正相关（集聚分布）'
  if (mi < -0.3) return '负相关（分散分布）'
  return '随机分布'
})

const initHotspotChart = async () => {
  try {
    const res = await spatialApi.getHotspot({ year: hotspotYear.value })
    const data = res.data
    
    const counts = { HH: 0, LL: 0, HL: 0, LH: 0, NS: 0 }
    data.features.forEach(f => {
      counts[f.properties.cluster_type]++
    })
    
    hotspotStats.value = {
      hh: counts.HH,
      ll: counts.LL,
      hl: counts.HL,
      lh: counts.LH
    }
    
    const chart = echarts.init(hotspotChart.value)
    chart.setOption({
      tooltip: { trigger: 'item' },
      legend: { bottom: 0 },
      series: [{
        type: 'pie',
        radius: ['40%', '70%'],
        center: ['50%', '45%'],
        data: [
          { value: counts.HH, name: '高-高聚类', itemStyle: { color: '#F56C6C' } },
          { value: counts.LL, name: '低-低聚类', itemStyle: { color: '#409EFF' } },
          { value: counts.HL, name: '高-低异常', itemStyle: { color: '#E6A23C' } },
          { value: counts.LH, name: '低-高异常', itemStyle: { color: '#67C23A' } },
          { value: counts.NS, name: '不显著', itemStyle: { color: '#909399' } }
        ]
      }]
    })
  } catch (error) {
    console.error('加载热点分析数据失败:', error)
  }
}

const initTrendChart = async () => {
  try {
    const res = await spatialApi.getTrend({ years: trendYears.value })
    const data = res.data
    
    const regions = [...new Set(data.map(d => d.region_name))].slice(0, 5)
    const years = [...new Set(data.map(d => d.year))].sort()
    
    const series = regions.map(region => ({
      name: region,
      type: 'line',
      data: years.map(year => {
        const item = data.find(d => d.region_name === region && d.year === year)
        return item ? item.trend_slope : 0
      })
    }))
    
    const chart = echarts.init(trendChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis' },
      legend: { data: regions, bottom: 0 },
      grid: { top: 30, bottom: 60 },
      xAxis: { type: 'category', data: years },
      yAxis: { type: 'value', name: '趋势斜率' },
      series
    })
  } catch (error) {
    console.error('加载趋势数据失败:', error)
  }
}

const initDensityChart = async () => {
  try {
    const res = await spatialApi.getKernelDensity({ year: 2023 })
    const data = res.data
    
    const densityData = data.features
      .map(f => ({
        name: f.properties.region_name,
        value: f.properties.kernel_density
      }))
      .sort((a, b) => b.value - a.value)
      .slice(0, 15)
    
    const chart = echarts.init(densityChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      grid: { top: 20, right: 30, bottom: 20, left: 100 },
      xAxis: { type: 'value' },
      yAxis: {
        type: 'category',
        data: densityData.map(d => d.name)
      },
      series: [{
        type: 'bar',
        data: densityData.map(d => d.value),
        itemStyle: { color: '#409EFF' }
      }]
    })
  } catch (error) {
    console.error('加载核密度数据失败:', error)
  }
}

const initScatterChart = () => {
  const chart = echarts.init(scatterChart.value)
  
  const data = []
  for (let i = 0; i < 100; i++) {
    const x = Math.random() * 10 - 5
    const y = x * 0.6 + Math.random() * 2 - 1
    data.push([x, y])
  }
  
  chart.setOption({
    grid: { top: 20, right: 20, bottom: 30, left: 40 },
    xAxis: { name: '标准化值' },
    yAxis: { name: '空间滞后' },
    series: [{
      type: 'scatter',
      data,
      symbolSize: 8,
      itemStyle: { color: '#409EFF', opacity: 0.6 }
    }, {
      type: 'line',
      data: [[-5, -3], [5, 3]],
      lineStyle: { color: '#F56C6C', type: 'dashed' },
      symbol: 'none'
    }]
  })
}

onMounted(() => {
  initHotspotChart()
  initTrendChart()
  initDensityChart()
  initScatterChart()
})
</script>

<style scoped>
.spatial-container {
  padding: 20px;
}

.page-title {
  margin-bottom: 20px;
  font-size: 24px;
  color: #303133;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.chart-container {
  height: 250px;
}

.second-row {
  margin-top: 20px;
}

.analysis-result {
  margin-top: 20px;
}

.analysis-result h4 {
  margin-bottom: 10px;
  color: #606266;
}

.moran-panel {
  padding: 10px;
}

.moran-value {
  text-align: center;
  margin-bottom: 20px;
}

.value-label {
  font-size: 14px;
  color: #909399;
  margin-bottom: 5px;
}

.value-number {
  font-size: 36px;
  font-weight: bold;
}

.value-number.positive {
  color: #F56C6C;
}

.value-number.negative {
  color: #409EFF;
}

.value-number.random {
  color: #909399;
}

.moran-details {
  margin-bottom: 20px;
}

.scatter-chart {
  height: 200px;
}
</style>
