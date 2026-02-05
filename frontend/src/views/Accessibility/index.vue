<template>
  <div class="accessibility-container">
    <h1 class="page-title">可及性分析</h1>
    
    <!-- 概览卡片 -->
    <el-row :gutter="20">
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background: #409EFF;">
            <el-icon><Timer /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ summary.avg_time.toFixed(1) }}分钟</div>
            <div class="stat-label">平均可达时间</div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background: #F56C6C;">
            <el-icon><Warning /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ summary.desert_count }}</div>
            <div class="stat-label">医疗荒漠区域</div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background: #67C23A;">
            <el-icon><Location /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ summary.desert_rate.toFixed(1) }}%</div>
            <div class="stat-label">医疗荒漠占比</div>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="6">
        <el-card class="stat-card">
          <div class="stat-icon" style="background: #E6A23C;">
            <el-icon><TrendCharts /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ summary.access_index.toFixed(3) }}</div>
            <div class="stat-label">平均可及性指数</div>
          </div>
        </el-card>
      </el-col>
    </el-row>
    
    <!-- 分析方法 -->
    <el-row :gutter="20" class="second-row">
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>缓冲区分析 (距离可达性)</span>
          </template>
          
          <div ref="bufferChart" class="chart-container"></div>
          
          <div class="buffer-legend">
            <el-row :gutter="10">
              <el-col :span="8">
                <div class="legend-box">
                  <div class="legend-color" style="background: #67C23A;"></div>
                  <div class="legend-text">
                    <div class="legend-title">5km内</div>
                    <div class="legend-desc">步行可达</div>
                  </div>
                </div>
              </el-col>
              <el-col :span="8">
                <div class="legend-box">
                  <div class="legend-color" style="background: #E6A23C;"></div>
                  <div class="legend-text">
                    <div class="legend-title">15km内</div>
                    <div class="legend-desc">骑行可达</div>
                  </div>
                </div>
              </el-col>
              <el-col :span="8">
                <div class="legend-box">
                  <div class="legend-color" style="background: #F56C6C;"></div>
                  <div class="legend-text">
                    <div class="legend-title">30km内</div>
                    <div class="legend-desc">驾车可达</div>
                  </div>
                </div>
              </el-col>
            </el-row>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>网络分析 (时间可达性)</span>
          </template>
          
          <div ref="networkChart" class="chart-container"></div>
          
          <div class="time-distribution">
            <el-descriptions :column="2" border>
              <el-descriptions-item label="<15分钟">{{ timeDistribution.less15 }}%</el-descriptions-item>
              <el-descriptions-item label="15-30分钟">{{ timeDistribution.min15_30 }}%</el-descriptions-item>
              <el-descriptions-item label="30-60分钟">{{ timeDistribution.min30_60 }}%</el-descriptions-item>
              <el-descriptions-item label=">60分钟">{{ timeDistribution.more60 }}%</el-descriptions-item>
            </el-descriptions>
          </div>
        </el-card>
      </el-col>
    </el-row>
    
    <!-- 2SFCA分析 -->
    <el-row :gutter="20" class="third-row">
      <el-col :span="12">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>两步移动搜索法 (2SFCA)</span>
              <el-tooltip content="同时考虑供给点服务能力、需求点规模及旅行阻抗的精确可达性测算">
                <el-icon><InfoFilled /></el-icon>
              </el-tooltip>
            </div>
          </template>
          
          <div ref="sfcaChart" class="chart-container"></div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>医疗荒漠识别</span>
          </template>
          
          <el-table :data="medicalDeserts" border stripe height="350">
            <el-table-column type="index" label="序号" width="60" align="center" />
            <el-table-column prop="region_name" label="区域名称" min-width="150" />
            <el-table-column prop="nearest_time" label="最近时间(分)" width="110" align="right">
              <template #default="scope">
                <span style="color: #F56C6C;">{{ scope.row.nearest_time.toFixed(1) }}</span>
              </template>
            </el-table-column>
            
            <el-table-column prop="access_index" label="可及性指数" width="110" align="right">
              <template #default="scope">
                <span style="color: #F56C6C;">{{ scope.row.access_index.toFixed(3) }}</span>
              </template>
            </el-table-column>
            
            <el-table-column prop="supply_demand_ratio" label="供需比" width="90" align="right" />
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted, reactive } from 'vue'
import * as echarts from 'echarts'
import { accessibilityApi } from '@/api'

const summary = ref({
  avg_time: 28.5,
  desert_count: 156,
  desert_rate: 12.3,
  access_index: 0.652
})

const timeDistribution = reactive({
  less15: 35.2,
  min15_30: 42.8,
  min30_60: 15.6,
  more60: 6.4
})

const medicalDeserts = ref([])

const bufferChart = ref(null)
const networkChart = ref(null)
const sfcaChart = ref(null)

const loadSummary = async () => {
  try {
    const res = await accessibilityApi.getSummary({ year: 2023 })
    summary.value = res.data
  } catch (error) {
    console.error('加载汇总数据失败:', error)
  }
}

const initBufferChart = async () => {
  try {
    const res = await accessibilityApi.getBuffer({ year: 2023 })
    const data = res.data.slice(0, 10)
    
    const chart = echarts.init(bufferChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      legend: { data: ['5km内', '15km内', '30km内'], bottom: 0 },
      grid: { top: 30, bottom: 50, left: 80 },
      xAxis: { type: 'value', name: '机构数量' },
      yAxis: {
        type: 'category',
        data: data.map(d => d.region_name).reverse()
      },
      series: [
        {
          name: '5km内',
          type: 'bar',
          stack: 'total',
          data: data.map(d => d.buffer_5km_count).reverse(),
          itemStyle: { color: '#67C23A' }
        },
        {
          name: '15km内',
          type: 'bar',
          stack: 'total',
          data: data.map(d => d.buffer_15km_count).reverse(),
          itemStyle: { color: '#E6A23C' }
        },
        {
          name: '30km内',
          type: 'bar',
          stack: 'total',
          data: data.map(d => d.buffer_30km_count).reverse(),
          itemStyle: { color: '#F56C6C' }
        }
      ]
    })
  } catch (error) {
    console.error('加载缓冲区数据失败:', error)
  }
}

const initNetworkChart = async () => {
  try {
    const res = await accessibilityApi.getNetwork({ year: 2023 })
    const data = res.data
    
    const timeRanges = {
      '0-15分钟': 0,
      '15-30分钟': 0,
      '30-60分钟': 0,
      '60分钟以上': 0
    }
    
    data.forEach(d => {
      const time = d.nearest_time
      if (time <= 15) timeRanges['0-15分钟']++
      else if (time <= 30) timeRanges['15-30分钟']++
      else if (time <= 60) timeRanges['30-60分钟']++
      else timeRanges['60分钟以上']++
    })
    
    const chart = echarts.init(networkChart.value)
    chart.setOption({
      tooltip: { trigger: 'item' },
      legend: { bottom: 0 },
      series: [{
        type: 'pie',
        radius: ['40%', '70%'],
        center: ['50%', '45%'],
        data: [
          { value: timeRanges['0-15分钟'], name: '0-15分钟', itemStyle: { color: '#67C23A' } },
          { value: timeRanges['15-30分钟'], name: '15-30分钟', itemStyle: { color: '#409EFF' } },
          { value: timeRanges['30-60分钟'], name: '30-60分钟', itemStyle: { color: '#E6A23C' } },
          { value: timeRanges['60分钟以上'], name: '60分钟以上', itemStyle: { color: '#F56C6C' } }
        ]
      }]
    })
  } catch (error) {
    console.error('加载网络分析数据失败:', error)
  }
}

const initSFCAChart = async () => {
  try {
    const res = await accessibilityApi.get2SFCA({ year: 2023 })
    const data = res.data.slice(0, 15)
    
    medicalDeserts.value = data.filter(d => d.is_medical_desert).slice(0, 10)
    
    const chart = echarts.init(sfcaChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      grid: { top: 30, bottom: 20, left: 100 },
      xAxis: { type: 'value', name: '可及性指数', max: 1 },
      yAxis: {
        type: 'category',
        data: data.map(d => d.region_name).reverse()
      },
      series: [{
        type: 'bar',
        data: data.map(d => ({
          value: d.access_index,
          itemStyle: {
            color: d.access_index < 0.3 ? '#F56C6C' :
                   d.access_index < 0.6 ? '#E6A23C' : '#67C23A'
          }
        })).reverse()
      }]
    })
  } catch (error) {
    console.error('加载2SFCA数据失败:', error)
  }
}

onMounted(() => {
  loadSummary()
  initBufferChart()
  initNetworkChart()
  initSFCAChart()
})
</script>

<style scoped>
.accessibility-container {
  padding: 20px;
}

.page-title {
  margin-bottom: 20px;
  font-size: 24px;
  color: #303133;
}

.stat-card {
  display: flex;
  align-items: center;
  padding: 20px;
}

.stat-icon {
  width: 60px;
  height: 60px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 15px;
}

.stat-icon .el-icon {
  font-size: 30px;
  color: white;
}

.stat-value {
  font-size: 24px;
  font-weight: bold;
  color: #303133;
}

.stat-label {
  font-size: 14px;
  color: #909399;
  margin-top: 5px;
}

.second-row {
  margin-top: 20px;
}

.third-row {
  margin-top: 20px;
}

.chart-container {
  height: 280px;
}

.buffer-legend {
  margin-top: 15px;
  padding-top: 15px;
  border-top: 1px solid #EBEEF5;
}

.legend-box {
  display: flex;
  align-items: center;
}

.legend-color {
  width: 40px;
  height: 40px;
  border-radius: 4px;
  margin-right: 10px;
}

.legend-title {
  font-weight: bold;
  color: #303133;
}

.legend-desc {
  font-size: 12px;
  color: #909399;
}

.time-distribution {
  margin-top: 15px;
}

.card-header {
  display: flex;
  align-items: center;
  gap: 10px;
}
</style>
