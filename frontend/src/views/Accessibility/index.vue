<template>
  <div class="accessibility-container">
    <h1 class="page-title">可及性分析</h1>
    
    <!-- 筛选条件 -->
    <div class="filter-bar compact">
      <div class="filter-item">
        <span class="filter-label">年份</span>
        <el-select v-model="filterYear" size="small" class="tech-input" @change="updateAnalysis">
          <el-option label="2023年" value="2023" />
          <el-option label="2022年" value="2022" />
          <el-option label="2021年" value="2021" />
        </el-select>
      </div>
      <div class="filter-item">
        <span class="filter-label">区域</span>
        <el-select v-model="filterRegion" size="small" class="tech-input" @change="updateAnalysis" placeholder="选择省份">
          <el-option label="全国" value="" />
          <el-option v-for="province in allProvinces" :key="province" :label="province" :value="province" />
        </el-select>
      </div>
      <div class="filter-item">
        <span class="filter-label">出行方式</span>
        <el-select v-model="travelMode" size="small" class="tech-input" @change="updateAnalysis">
          <el-option label="步行" value="walking" />
          <el-option label="骑行" value="cycling" />
          <el-option label="驾车" value="driving" />
        </el-select>
      </div>
      <div class="filter-item">
        <span class="filter-label">资源类型</span>
        <el-select v-model="resourceType" size="small" class="tech-input" @change="updateAnalysis">
          <el-option label="全部" value="" />
          <el-option label="三级医院" value="level3" />
          <el-option label="二级医院" value="level2" />
          <el-option label="一级及以下" value="level1" />
        </el-select>
      </div>
      <div class="filter-actions">
        <el-button type="primary" size="small" class="download-btn" @click="downloadReport">
          <el-icon><Download /></el-icon>
          下载报告
        </el-button>
      </div>
    </div>
    
    <!-- 概览指标 -->
    <div class="metrics-row compact">
      <div class="metric-card tech-card" v-for="(metric, index) in currentMetrics" :key="index">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="metric-icon" :style="{ background: metric.color }">
          <el-icon><component :is="metric.icon" /></el-icon>
        </div>
        <div class="metric-info">
          <div class="metric-value" :style="{ color: metric.color }">{{ metric.value }}</div>
          <div class="metric-label">{{ metric.label }}</div>
          <div class="metric-desc" v-if="metric.desc">{{ metric.desc }}</div>
        </div>
      </div>
    </div>
    
    <!-- 图表区域 -->
    <div class="charts-row compact">
      <!-- 缓冲区分析 -->
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 缓冲区覆盖分析</span>
          <span class="tech-tag cyan">{{ travelModeLabel }}</span>
        </div>
        <div ref="bufferChart" class="chart-container"></div>
        <div class="buffer-legend compact">
          <div class="legend-item">
            <span class="legend-color" style="background: #67C23A;"></span>
            <span>5km内: {{ bufferData[0] }}%</span>
          </div>
          <div class="legend-item">
            <span class="legend-color" style="background: #E6A23C;"></span>
            <span>15km内: {{ bufferData[1] }}%</span>
          </div>
          <div class="legend-item">
            <span class="legend-color" style="background: #F56C6C;"></span>
            <span>30km内: {{ bufferData[2] }}%</span>
          </div>
        </div>
      </div>
      
      <!-- 网络分析 -->
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 时间可达性分析</span>
          <span class="tech-tag green">网络分析</span>
        </div>
        <div ref="networkChart" class="chart-container"></div>
        <div class="time-summary">
          <div class="time-item">
            <span class="time-label"><15分钟</span>
            <span class="time-value good">{{ timeData[0] }}%</span>
          </div>
          <div class="time-item">
            <span class="time-label">15-30分钟</span>
            <span class="time-value normal">{{ timeData[1] }}%</span>
          </div>
          <div class="time-item">
            <span class="time-label">30-60分钟</span>
            <span class="time-value warning">{{ timeData[2] }}%</span>
          </div>
          <div class="time-item">
            <span class="time-label">>60分钟</span>
            <span class="time-value danger">{{ timeData[3] }}%</span>
          </div>
        </div>
      </div>
    </div>
    
    <!-- 第二行图表 -->
    <div class="charts-row compact">
      <!-- 2SFCA -->
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 两步移动搜索法</span>
          <span class="tech-tag purple">2SFCA</span>
        </div>
        <div ref="sfcaChart" class="chart-container"></div>
        <div class="sfca-summary">
          <span>平均可及性: <strong>{{ sfcaAvg }}</strong></span>
          <span>最高: <strong>{{ sfcaMax }}</strong></span>
          <span>最低: <strong>{{ sfcaMin }}</strong></span>
        </div>
      </div>
      
      <!-- 医疗荒漠 -->
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 医疗荒漠识别</span>
          <span class="tech-tag" :class="desertLevel">{{ desertText }}</span>
        </div>
        <div class="desert-content">
          <div class="desert-stats">
            <div class="desert-stat">
              <span class="stat-label">荒漠区域</span>
              <span class="stat-value red">{{ desertCount }}个</span>
            </div>
            <div class="desert-stat">
              <span class="stat-label">影响人口</span>
              <span class="stat-value yellow">{{ desertPopulation }}万人</span>
            </div>
            <div class="desert-stat">
              <span class="stat-label">平均最近距离</span>
              <span class="stat-value">{{ desertDistance }}km</span>
            </div>
          </div>
          <div ref="desertChart" class="chart-container small"></div>
        </div>
      </div>
    </div>
    
    <!-- 第三行：详细数据表格 -->
    <div class="data-table-row">
      <div class="chart-card tech-card full-width">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 各区县可及性详细数据</span>
        </div>
        <el-table :data="accessibilityTableData" size="small" class="tech-table" :max-height="250">
          <el-table-column prop="district" label="区县" width="120" />
          <el-table-column prop="buffer_5km" label="5km覆盖" width="90">
            <template #default="scope">
              <span :style="{ color: scope.row.buffer_5km > 80 ? '#67C23A' : '#E6A23C' }">{{ scope.row.buffer_5km }}%</span>
            </template>
          </el-table-column>
          <el-table-column prop="buffer_15km" label="15km覆盖" width="90" />
          <el-table-column prop="avg_time" label="平均时间" width="90">
            <template #default="scope">
              <span :style="{ color: scope.row.avg_time < 30 ? '#67C23A' : scope.row.avg_time < 60 ? '#E6A23C' : '#F56C6C' }">{{ scope.row.avg_time }}分</span>
            </template>
          </el-table-column>
          <el-table-column prop="sfca_score" label="2SFCA" width="90" />
          <el-table-column prop="desert_status" label="荒漠状态" width="100">
            <template #default="scope">
              <el-tag :type="scope.row.desert_status === '否' ? 'success' : 'danger'" size="small">{{ scope.row.desert_status }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="nearest_hospital" label="最近医院" width="120" />
          <el-table-column prop="population" label="人口(万)" width="90" />
        </el-table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import { Download, Timer, Warning, Location, TrendCharts } from '@element-plus/icons-vue'

const filterYear = ref('2023')
const filterRegion = ref('')
const travelMode = ref('walking')
const resourceType = ref('')

const downloadReport = () => {
  alert(`正在生成${currentRegionName.value}可及性分析报告...`)
}

const allProvinces = [
  '北京市', '天津市', '上海市', '重庆市',
  '河北省', '山西省', '辽宁省', '吉林省', '黑龙江省',
  '江苏省', '浙江省', '安徽省', '福建省', '江西省', '山东省',
  '河南省', '湖北省', '湖南省', '广东省', '海南省',
  '四川省', '贵州省', '云南省', '陕西省', '甘肃省', '青海省',
  '内蒙古自治区', '广西壮族自治区', '西藏自治区',
  '宁夏回族自治区', '新疆维吾尔自治区'
]

// 地区数据映射
const regionDataMap = {
  '': {
    metrics: [
      { label: '平均可达时间', value: '28.5分', desc: '全国平均', color: '#00d4ff', icon: Timer },
      { label: '医疗荒漠区域', value: '156个', desc: '占全国12.3%', color: '#ff3366', icon: Warning },
      { label: '5km覆盖率', value: '68.5%', desc: '步行可达', color: '#00ff88', icon: Location },
      { label: '平均2SFCA', value: '0.652', desc: '供需比', color: '#ffcc00', icon: TrendCharts }
    ],
    buffer: [68.5, 85.2, 94.3],
    time: [35.2, 42.8, 15.6, 6.4],
    sfca: { avg: '0.652', max: '0.985', min: '0.125' },
    desert: { count: 156, population: 2850, distance: 45.2, level: 'warning', text: '中度' }
  },
  '北京市': {
    metrics: [
      { label: '平均可达时间', value: '12.5分', desc: '一线城市最优', color: '#00d4ff', icon: Timer },
      { label: '医疗荒漠区域', value: '0个', desc: '全覆盖', color: '#00ff88', icon: Warning },
      { label: '5km覆盖率', value: '95.2%', desc: '步行可达', color: '#00ff88', icon: Location },
      { label: '平均2SFCA', value: '0.925', desc: '供需充足', color: '#ffcc00', icon: TrendCharts }
    ],
    buffer: [95.2, 98.8, 99.9],
    time: [68.5, 25.2, 5.8, 0.5],
    sfca: { avg: '0.925', max: '1.250', min: '0.680' },
    desert: { count: 0, population: 0, distance: 2.8, level: 'success', text: '无荒漠' }
  },
  '上海市': {
    metrics: [
      { label: '平均可达时间', value: '14.2分', desc: '覆盖优秀', color: '#00d4ff', icon: Timer },
      { label: '医疗荒漠区域', value: '0个', desc: '全覆盖', color: '#00ff88', icon: Warning },
      { label: '5km覆盖率', value: '92.8%', desc: '步行可达', color: '#00ff88', icon: Location },
      { label: '平均2SFCA', value: '0.898', desc: '供需充足', color: '#ffcc00', icon: TrendCharts }
    ],
    buffer: [92.8, 97.5, 99.5],
    time: [62.5, 28.5, 8.2, 0.8],
    sfca: { avg: '0.898', max: '1.180', min: '0.620' },
    desert: { count: 0, population: 0, distance: 3.5, level: 'success', text: '无荒漠' }
  },
  '广东省': {
    metrics: [
      { label: '平均可达时间', value: '22.5分', desc: '珠三角优秀', color: '#00d4ff', icon: Timer },
      { label: '医疗荒漠区域', value: '8个', desc: '粤北山区', color: '#E6A23C', icon: Warning },
      { label: '5km覆盖率', value: '78.5%', desc: '步行可达', color: '#00ff88', icon: Location },
      { label: '平均2SFCA', value: '0.785', desc: '供需平衡', color: '#ffcc00', icon: TrendCharts }
    ],
    buffer: [78.5, 89.2, 96.5],
    time: [45.2, 35.8, 14.5, 4.5],
    sfca: { avg: '0.785', max: '1.050', min: '0.320' },
    desert: { count: 8, population: 125, distance: 28.5, level: 'warning', text: '轻度' }
  },
  '西藏自治区': {
    metrics: [
      { label: '平均可达时间', value: '125.8分', desc: '地广人稀', color: '#ff3366', icon: Timer },
      { label: '医疗荒漠区域', value: '45个', desc: '占区县75%', color: '#ff3366', icon: Warning },
      { label: '5km覆盖率', value: '12.5%', desc: '步行可达', color: '#F56C6C', icon: Location },
      { label: '平均2SFCA', value: '0.125', desc: '严重不足', color: '#ff3366', icon: TrendCharts }
    ],
    buffer: [12.5, 28.5, 52.8],
    time: [2.8, 8.5, 22.5, 66.2],
    sfca: { avg: '0.125', max: '0.450', min: '0.025' },
    desert: { count: 45, population: 185, distance: 158.5, level: 'danger', text: '严重' }
  },
  '青海省': {
    metrics: [
      { label: '平均可达时间', value: '95.5分', desc: '高原地区', color: '#ff3366', icon: Timer },
      { label: '医疗荒漠区域', value: '32个', desc: '占区县68%', color: '#ff3366', icon: Warning },
      { label: '5km覆盖率', value: '18.2%', desc: '步行可达', color: '#F56C6C', icon: Location },
      { label: '平均2SFCA', value: '0.158', desc: '严重不足', color: '#ff3366', icon: TrendCharts }
    ],
    buffer: [18.2, 35.5, 58.2],
    time: [5.2, 12.5, 28.5, 53.8],
    sfca: { avg: '0.158', max: '0.520', min: '0.035' },
    desert: { count: 32, population: 120, distance: 125.8, level: 'danger', text: '严重' }
  }
}

const currentMetrics = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.metrics
})

const bufferData = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.buffer
})

const timeData = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.time
})

const sfcaAvg = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).sfca.avg)
const sfcaMax = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).sfca.max)
const sfcaMin = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).sfca.min)

const desertCount = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).desert.count)
const desertPopulation = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).desert.population)
const desertDistance = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).desert.distance)
const desertLevel = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).desert.level)
const desertText = computed(() => (regionDataMap[filterRegion.value] || regionDataMap['']).desert.text)

const currentRegionName = computed(() => filterRegion.value || '全国')
const travelModeLabel = computed(() => {
  const labels = { walking: '步行', cycling: '骑行', driving: '驾车' }
  return labels[travelMode.value]
})

// 表格数据
const accessibilityTableData = computed(() => {
  const region = filterRegion.value
  if (region === '北京市') {
    return [
      { district: '东城区', buffer_5km: 98.5, buffer_15km: 100, avg_time: 8.5, sfca_score: 1.25, desert_status: '否', nearest_hospital: '协和医院', population: 85 },
      { district: '西城区', buffer_5km: 97.2, buffer_15km: 100, avg_time: 9.2, sfca_score: 1.18, desert_status: '否', nearest_hospital: '人民医院', population: 120 },
      { district: '朝阳区', buffer_5km: 92.5, buffer_15km: 99.5, avg_time: 12.5, sfca_score: 0.95, desert_status: '否', nearest_hospital: '朝阳医院', population: 350 },
      { district: '海淀区', buffer_5km: 94.8, buffer_15km: 99.8, avg_time: 11.2, sfca_score: 1.05, desert_status: '否', nearest_hospital: '北医三院', population: 320 },
      { district: '丰台区', buffer_5km: 88.5, buffer_15km: 98.2, avg_time: 16.8, sfca_score: 0.82, desert_status: '否', nearest_hospital: '天坛医院', population: 210 },
      { district: '通州区', buffer_5km: 82.5, buffer_15km: 95.8, avg_time: 22.5, sfca_score: 0.68, desert_status: '否', nearest_hospital: '潞河医院', population: 185 },
      { district: '昌平区', buffer_5km: 75.2, buffer_15km: 92.5, avg_time: 28.5, sfca_score: 0.58, desert_status: '否', nearest_hospital: '昌平医院', population: 195 },
      { district: '大兴区', buffer_5km: 78.5, buffer_15km: 94.2, avg_time: 25.2, sfca_score: 0.62, desert_status: '否', nearest_hospital: '仁和医院', population: 175 }
    ]
  } else if (region === '西藏自治区') {
    return [
      { district: '城关区', buffer_5km: 45.2, buffer_15km: 78.5, avg_time: 35.5, sfca_score: 0.45, desert_status: '否', nearest_hospital: '自治区医院', population: 28 },
      { district: '堆龙德庆区', buffer_5km: 15.2, buffer_15km: 42.5, avg_time: 85.2, sfca_score: 0.15, desert_status: '是', nearest_hospital: '区卫生院', population: 8 },
      { district: '达孜区', buffer_5km: 8.5, buffer_15km: 28.5, avg_time: 125.8, sfca_score: 0.08, desert_status: '是', nearest_hospital: '乡卫生院', population: 3 },
      { district: '林周县', buffer_5km: 5.2, buffer_15km: 18.5, avg_time: 185.5, sfca_score: 0.05, desert_status: '是', nearest_hospital: '县医院', population: 6 },
      { district: '当雄县', buffer_5km: 3.5, buffer_15km: 12.5, avg_time: 225.8, sfca_score: 0.03, desert_status: '是', nearest_hospital: '县医院', population: 5 },
      { district: '尼木县', buffer_5km: 4.2, buffer_15km: 15.2, avg_time: 195.2, sfca_score: 0.04, desert_status: '是', nearest_hospital: '县医院', population: 3 },
      { district: '曲水县', buffer_5km: 6.8, buffer_15km: 22.5, avg_time: 145.5, sfca_score: 0.06, desert_status: '是', nearest_hospital: '县医院', population: 4 },
      { district: '墨竹工卡县', buffer_5km: 2.5, buffer_15km: 8.5, avg_time: 265.8, sfca_score: 0.02, desert_status: '是', nearest_hospital: '乡卫生院', population: 5 }
    ]
  }
  // 默认全国数据
  return [
    { district: '北京城区', buffer_5km: 95.2, buffer_15km: 99.8, avg_time: 12.5, sfca_score: 0.92, desert_status: '否', nearest_hospital: '三甲医院', population: 1500 },
    { district: '上海城区', buffer_5km: 92.8, buffer_15km: 99.2, avg_time: 14.2, sfca_score: 0.88, desert_status: '否', nearest_hospital: '三甲医院', population: 1800 },
    { district: '广州城区', buffer_5km: 88.5, buffer_15km: 97.5, avg_time: 18.5, sfca_score: 0.78, desert_status: '否', nearest_hospital: '三甲医院', population: 1200 },
    { district: '成都城区', buffer_5km: 85.2, buffer_15km: 95.8, avg_time: 22.5, sfca_score: 0.72, desert_status: '否', nearest_hospital: '三甲医院', population: 950 },
    { district: '武汉城区', buffer_5km: 82.5, buffer_15km: 94.2, avg_time: 25.8, sfca_score: 0.68, desert_status: '否', nearest_hospital: '三甲医院', population: 850 },
    { district: '西安城区', buffer_5km: 80.2, buffer_15km: 92.5, avg_time: 28.2, sfca_score: 0.62, desert_status: '否', nearest_hospital: '三甲医院', population: 780 },
    { district: '西藏牧区', buffer_5km: 8.5, buffer_15km: 22.5, avg_time: 185.5, sfca_score: 0.05, desert_status: '是', nearest_hospital: '县医院', population: 120 },
    { district: '青海牧区', buffer_5km: 12.5, buffer_15km: 32.5, avg_time: 145.2, sfca_score: 0.08, desert_status: '是', nearest_hospital: '县医院', population: 95 }
  ]
})

const bufferChart = ref(null)
const networkChart = ref(null)
const sfcaChart = ref(null)
const desertChart = ref(null)
let charts = {}

const updateAnalysis = () => {
  initBufferChart()
  initNetworkChart()
  initSFCAChart()
  initDesertChart()
}

const initBufferChart = () => {
  if (!charts.buffer) charts.buffer = echarts.init(bufferChart.value)
  const data = bufferData.value
  
  charts.buffer.setOption({
    tooltip: { 
      trigger: 'axis', 
      axisPointer: { type: 'shadow' },
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    grid: { top: 20, bottom: 20, left: 50, right: 20 },
    xAxis: { 
      type: 'category',
      data: ['5km内', '15km内', '30km内'],
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 11 }
    },
    yAxis: { 
      type: 'value', 
      max: 100,
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 10, formatter: '{value}%' },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [{
      type: 'bar',
      data: [
        { value: data[0], itemStyle: { color: '#67C23A' } },
        { value: data[1], itemStyle: { color: '#E6A23C' } },
        { value: data[2], itemStyle: { color: '#F56C6C' } }
      ],
      barWidth: '50%',
      label: { show: true, position: 'top', color: '#fff', formatter: '{c}%' }
    }]
  })
}

const initNetworkChart = () => {
  if (!charts.network) charts.network = echarts.init(networkChart.value)
  const data = timeData.value
  
  charts.network.setOption({
    tooltip: { 
      trigger: 'item',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    legend: { 
      bottom: 0,
      textStyle: { color: 'rgba(255,255,255,0.7)', fontSize: 10 },
      itemWidth: 10,
      itemHeight: 10
    },
    series: [{
      type: 'pie',
      radius: ['40%', '65%'],
      center: ['50%', '45%'],
      label: { show: true, color: '#fff', fontSize: 10, formatter: '{b}\n{c}%' },
      data: [
        { value: data[0], name: '<15分钟', itemStyle: { color: '#67C23A' } },
        { value: data[1], name: '15-30分钟', itemStyle: { color: '#00d4ff' } },
        { value: data[2], name: '30-60分钟', itemStyle: { color: '#E6A23C' } },
        { value: data[3], name: '>60分钟', itemStyle: { color: '#F56C6C' } }
      ]
    }]
  })
}

const initSFCAChart = () => {
  if (!charts.sfca) charts.sfca = echarts.init(sfcaChart.value)
  
  const region = filterRegion.value || '全国'
  const sfcaData = {
    '全国': [0.125, 0.185, 0.245, 0.325, 0.425, 0.525, 0.625, 0.725, 0.825, 0.925],
    '北京市': [0.68, 0.72, 0.78, 0.82, 0.88, 0.92, 0.98, 1.05, 1.12, 1.25],
    '上海市': [0.62, 0.68, 0.72, 0.78, 0.85, 0.9, 0.95, 1.02, 1.08, 1.18],
    '广东省': [0.32, 0.42, 0.52, 0.62, 0.72, 0.82, 0.88, 0.92, 0.98, 1.05],
    '西藏自治区': [0.02, 0.03, 0.04, 0.05, 0.06, 0.08, 0.12, 0.18, 0.28, 0.45]
  }
  
  const data = sfcaData[region] || sfcaData['全国']
  
  charts.sfca.setOption({
    tooltip: { 
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    grid: { top: 20, bottom: 30, left: 50, right: 20 },
    xAxis: { 
      type: 'category',
      data: ['10%', '20%', '30%', '40%', '50%', '60%', '70%', '80%', '90%', '100%'],
      name: '人口累计',
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 9 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 9 }
    },
    yAxis: { 
      type: 'value',
      name: '可及性',
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 9 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 10 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [{
      type: 'line',
      data,
      smooth: true,
      lineStyle: { color: '#00d4ff', width: 2 },
      areaStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: 'rgba(0, 212, 255, 0.3)' },
          { offset: 1, color: 'rgba(0, 212, 255, 0)' }
        ])
      },
      itemStyle: { color: '#00d4ff' }
    }]
  })
}

const initDesertChart = () => {
  if (!charts.desert) charts.desert = echarts.init(desertChart.value)
  
  const region = filterRegion.value || '全国'
  const desertData = {
    '全国': [
      { name: '西藏', value: 45 },
      { name: '青海', value: 32 },
      { name: '新疆', value: 28 },
      { name: '内蒙古', value: 22 },
      { name: '甘肃', value: 18 },
      { name: '其他', value: 11 }
    ],
    '北京市': [],
    '西藏自治区': [
      { name: '牧区', value: 35 },
      { name: '半牧区', value: 8 },
      { name: '农区', value: 2 }
    ]
  }
  
  const data = desertData[region] || desertData['全国']
  
  if (data.length === 0) {
    charts.desert.setOption({
      title: { text: '无医疗荒漠', left: 'center', top: 'center', textStyle: { color: '#00ff88', fontSize: 16 } }
    })
    return
  }
  
  charts.desert.setOption({
    tooltip: { 
      trigger: 'item',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    series: [{
      type: 'pie',
      radius: ['35%', '60%'],
      center: ['50%', '50%'],
      label: { show: true, color: '#fff', fontSize: 10 },
      data
    }]
  })
}

onMounted(() => {
  updateAnalysis()
  window.addEventListener('resize', () => {
    Object.values(charts).forEach(chart => chart && chart.resize())
  })
})
</script>

<style scoped>
@import '@/styles/tech-theme.css';

.accessibility-container {
  padding: 16px;
}

.page-title {
  margin-bottom: 12px;
  font-size: 20px;
  color: var(--tech-cyan);
}

/* 紧凑筛选栏 */
.filter-bar.compact {
  display: flex;
  gap: 12px;
  margin-bottom: 12px;
  padding: 10px 16px;
  background: var(--tech-bg-card);
  border: var(--tech-border);
  border-radius: 8px;
  flex-wrap: wrap;
}

.filter-item {
  display: flex;
  align-items: center;
  gap: 6px;
}

.filter-label {
  color: var(--tech-cyan);
  font-size: 12px;
}

.filter-actions {
  margin-left: auto;
}

.download-btn {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(0, 119, 255, 0.3));
  border: 1px solid var(--tech-cyan);
  color: var(--tech-cyan);
}

/* 指标行 */
.metrics-row.compact {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
  margin-bottom: 12px;
}

.metric-card {
  display: flex;
  align-items: center;
  padding: 12px;
  position: relative;
}

.metric-icon {
  width: 45px;
  height: 45px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 12px;
}

.metric-icon .el-icon {
  font-size: 22px;
  color: white;
}

.metric-info {
  flex: 1;
}

.metric-value {
  font-size: 20px;
  font-weight: bold;
  margin-bottom: 2px;
}

.metric-label {
  font-size: 11px;
  color: var(--tech-text-muted);
  margin-bottom: 2px;
}

.metric-desc {
  font-size: 10px;
  color: var(--tech-text-secondary);
}

/* 图表行 */
.charts-row.compact {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
  margin-bottom: 12px;
}

.chart-card {
  padding: 12px;
  position: relative;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.tech-title {
  font-size: 13px;
  font-weight: 500;
}

.tech-tag {
  font-size: 10px;
  padding: 2px 6px;
  border-radius: 3px;
}

.tech-tag.cyan {
  background: rgba(0, 212, 255, 0.2);
  color: var(--tech-cyan);
  border: 1px solid var(--tech-cyan);
}

.tech-tag.green {
  background: rgba(0, 255, 136, 0.2);
  color: var(--tech-green);
  border: 1px solid var(--tech-green);
}

.tech-tag.purple {
  background: rgba(128, 0, 255, 0.2);
  color: #a855f7;
  border: 1px solid #a855f7;
}

.tech-tag.success {
  background: rgba(0, 255, 136, 0.2);
  color: var(--tech-green);
  border: 1px solid var(--tech-green);
}

.tech-tag.warning {
  background: rgba(255, 204, 0, 0.2);
  color: var(--tech-yellow);
  border: 1px solid var(--tech-yellow);
}

.tech-tag.danger {
  background: rgba(255, 51, 102, 0.2);
  color: var(--tech-red);
  border: 1px solid var(--tech-red);
}

.chart-container {
  height: 200px;
}

.chart-container.small {
  height: 160px;
}

/* 图例 */
.buffer-legend.compact {
  display: flex;
  gap: 16px;
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid rgba(0, 212, 255, 0.15);
  font-size: 11px;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 4px;
}

.legend-color {
  width: 10px;
  height: 10px;
  border-radius: 2px;
}

/* 时间摘要 */
.time-summary {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid rgba(0, 212, 255, 0.15);
}

.time-item {
  display: flex;
  justify-content: space-between;
  font-size: 11px;
}

.time-label {
  color: var(--tech-text-muted);
}

.time-value {
  font-weight: bold;
}

.time-value.good { color: var(--tech-green); }
.time-value.normal { color: var(--tech-cyan); }
.time-value.warning { color: var(--tech-yellow); }
.time-value.danger { color: var(--tech-red); }

/* SFCA摘要 */
.sfca-summary {
  display: flex;
  gap: 16px;
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid rgba(0, 212, 255, 0.15);
  font-size: 11px;
}

.sfca-summary span {
  color: var(--tech-text-secondary);
}

.sfca-summary strong {
  color: var(--tech-cyan);
  margin-left: 4px;
}

/* 医疗荒漠 */
.desert-content {
  display: flex;
  gap: 12px;
}

.desert-stats {
  flex: 0 0 120px;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.desert-stat {
  display: flex;
  flex-direction: column;
  padding: 8px;
  background: rgba(0, 0, 0, 0.2);
  border-radius: 6px;
}

.stat-label {
  font-size: 10px;
  color: var(--tech-text-muted);
  margin-bottom: 2px;
}

.stat-value {
  font-size: 16px;
  font-weight: bold;
}

.stat-value.red { color: var(--tech-red); }
.stat-value.yellow { color: var(--tech-yellow); }

/* 数据表格 */
.data-table-row {
  margin-bottom: 12px;
}

.full-width {
  width: 100%;
}

.tech-table {
  background: transparent;
}

.tech-table :deep(.el-table__header-wrapper th) {
  background: rgba(0, 212, 255, 0.1);
  color: var(--tech-cyan);
  font-size: 11px;
  padding: 6px 0;
}

.tech-table :deep(.el-table__body-wrapper td) {
  background: transparent;
  color: var(--tech-text-primary);
  font-size: 11px;
  padding: 4px 0;
  border-bottom: 1px solid rgba(0, 212, 255, 0.1);
}

.tech-table :deep(.el-table__row:hover > td) {
  background: rgba(0, 212, 255, 0.05);
}

:deep(.tech-input .el-input__wrapper) {
  background: rgba(0, 0, 0, 0.3);
  border: 1px solid rgba(0, 212, 255, 0.3);
  box-shadow: none;
}

:deep(.tech-input .el-input__inner) {
  color: #fff;
}
</style>
