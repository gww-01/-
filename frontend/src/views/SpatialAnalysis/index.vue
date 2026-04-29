<template>
  <div class="spatial-container">
    <h1 class="page-title">时空分析</h1>
    
    <!-- 筛选条件 -->
    <div class="filter-bar compact">
      <div class="filter-item">
        <span class="filter-label">年份</span>
        <el-select v-model="filterYear" size="small" class="tech-input" @change="updateAnalysis">
          <el-option label="2023年" value="2023" />
          <el-option label="2022年" value="2022" />
          <el-option label="2021年" value="2021" />
          <el-option label="2020年" value="2020" />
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
        <span class="filter-label">资源类型</span>
        <el-radio-group v-model="resourceType" size="small" @change="updateAnalysis">
          <el-radio-button label="hospitals">医院</el-radio-button>
          <el-radio-button label="beds">床位</el-radio-button>
          <el-radio-button label="doctors">医师</el-radio-button>
        </el-radio-group>
      </div>
      <div class="filter-item">
        <span class="filter-label">分析维度</span>
        <el-select v-model="analysisDimension" size="small" class="tech-input" @change="updateAnalysis">
          <el-option label="省域对比" value="province" />
          <el-option label="东中西对比" value="region" />
          <el-option label="城乡对比" value="urban_rural" />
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
        <div class="metric-title">{{ metric.title }}</div>
        <div class="metric-value" :style="{ color: metric.color }">{{ metric.value }}</div>
        <div class="metric-desc">{{ metric.desc }}</div>
      </div>
    </div>
    
    <!-- 第一行图表 -->
    <div class="charts-row compact">
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 资源分布热点分析</span>
          <span class="tech-tag cyan">Getis-Ord Gi*</span>
        </div>
        <div ref="hotspotChart" class="chart-container"></div>
        <div class="chart-summary">
          <span class="summary-item"><i class="dot red"></i>高-高聚类: {{ hotspotStats.hh }}个</span>
          <span class="summary-item"><i class="dot blue"></i>低-低聚类: {{ hotspotStats.ll }}个</span>
          <span class="summary-item"><i class="dot yellow"></i>异常值: {{ hotspotStats.hl + hotspotStats.lh }}个</span>
        </div>
      </div>
      
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - {{ resourceTypeLabel }}趋势变化</span>
          <span class="tech-tag green">2019-2023</span>
        </div>
        <div ref="trendChart" class="chart-container"></div>
        <div class="trend-summary">
          <span class="summary-item">增长率: <strong>{{ trendGrowth }}%</strong></span>
          <span class="summary-item">年均增长: <strong>{{ trendAvg }}%</strong></span>
        </div>
      </div>
    </div>
    
    <!-- 第二行图表 -->
    <div class="charts-row compact">
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">核密度估计 (KDE)</span>
          <span class="tech-tag purple">空间集聚度</span>
        </div>
        <div ref="densityChart" class="chart-container"></div>
        <div class="density-summary">
          <span class="summary-item">峰值区域: <strong>{{ densityPeak }}</strong></span>
          <span class="summary-item">集聚强度: <strong>{{ densityIntensity }}</strong></span>
        </div>
      </div>
      
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">空间自相关分析 (Moran's I)</span>
          <span class="tech-tag" :class="moranSignificance">{{ moranStats.p_value < 0.05 ? '显著' : '不显著' }}</span>
        </div>
        <div class="moran-panel">
          <div class="moran-main">
            <div class="moran-value">
              <span class="value-label">Moran's I</span>
              <span class="value-number" :class="getMoranClass">{{ moranStats.moran_i.toFixed(4) }}</span>
            </div>
            <div class="moran-details compact">
              <div class="detail-item"><span>Z得分:</span><strong>{{ moranStats.z_score.toFixed(2) }}</strong></div>
              <div class="detail-item"><span>P值:</span><strong>{{ moranStats.p_value.toFixed(4) }}</strong></div>
              <div class="detail-item"><span>空间模式:</span><strong>{{ getSpatialPattern }}</strong></div>
            </div>
          </div>
          <div ref="scatterChart" class="scatter-chart"></div>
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
          <span class="tech-title">{{ currentRegionName }} - 空间分析详细数据</span>
        </div>
        <el-table :data="spatialTableData" size="small" class="tech-table" :max-height="250">
          <el-table-column prop="region" label="地区" width="120" />
          <el-table-column prop="hotspot_type" label="热点类型" width="120">
            <template #default="scope">
              <el-tag :type="getHotspotTagType(scope.row.hotspot_type)" size="small">{{ scope.row.hotspot_type }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="gi_score" label="Gi*得分" width="100">
            <template #default="scope">
              <span :style="{ color: scope.row.gi_score > 1.96 ? '#F56C6C' : scope.row.gi_score < -1.96 ? '#409EFF' : '#E6A23C' }">{{ scope.row.gi_score.toFixed(2) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="moran_i" label="局部Moran" width="100" />
          <el-table-column prop="density" label="核密度" width="100" />
          <el-table-column prop="trend" label="趋势斜率" width="100">
            <template #default="scope">
              <span :class="scope.row.trend > 0 ? 'up' : 'down'">{{ scope.row.trend > 0 ? '↑' : '↓' }} {{ Math.abs(scope.row.trend).toFixed(3) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="significance" label="显著性" width="100">
            <template #default="scope">
              <el-tag :type="scope.row.significance === '显著' ? 'success' : 'info'" size="small">{{ scope.row.significance }}</el-tag>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed, watch } from 'vue'
import * as echarts from 'echarts'
import { Download } from '@element-plus/icons-vue'

const filterYear = ref('2023')
const filterRegion = ref('')
const resourceType = ref('hospitals')
const analysisDimension = ref('province')

const downloadReport = () => {
  alert(`正在生成${currentRegionName.value}时空分析报告...`)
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

// 示例数据 - 根据不同地区返回不同数据
const regionDataMap = {
  '': {
    metrics: [
      { title: 'Moran\'s I', value: '0.4523', desc: '显著正相关', color: '#00ff88' },
      { title: '热点区域', value: '12个', desc: '高-高聚类', color: '#F56C6C' },
      { title: '冷点区域', value: '8个', desc: '低-低聚类', color: '#409EFF' },
      { title: '集聚强度', value: '高', desc: '空间集聚明显', color: '#ffcc00' }
    ],
    hotspot: { hh: 12, ll: 8, hl: 3, lh: 5 },
    moran: { moran_i: 0.4523, z_score: 3.24, p_value: 0.0012 },
    densityPeak: '东部沿海地区',
    densityIntensity: '0.89',
    trendGrowth: '15.2',
    trendAvg: '3.04'
  },
  '北京市': {
    metrics: [
      { title: 'Moran\'s I', value: '0.3856', desc: '中度正相关', color: '#00d4ff' },
      { title: '热点区域', value: '3个', desc: '城区集聚', color: '#F56C6C' },
      { title: '冷点区域', value: '1个', desc: '郊区分散', color: '#409EFF' },
      { title: '集聚强度', value: '中高', desc: '核心-边缘结构', color: '#ffcc00' }
    ],
    hotspot: { hh: 3, ll: 1, hl: 1, lh: 0 },
    moran: { moran_i: 0.3856, z_score: 2.18, p_value: 0.029 },
    densityPeak: '中心城区',
    densityIntensity: '0.92',
    trendGrowth: '8.5',
    trendAvg: '1.70'
  },
  '上海市': {
    metrics: [
      { title: 'Moran\'s I', value: '0.4120', desc: '中度正相关', color: '#00d4ff' },
      { title: '热点区域', value: '4个', desc: '浦西集聚', color: '#F56C6C' },
      { title: '冷点区域', value: '2个', desc: '崇明分散', color: '#409EFF' },
      { title: '集聚强度', value: '高', desc: '多中心结构', color: '#ffcc00' }
    ],
    hotspot: { hh: 4, ll: 2, hl: 1, lh: 1 },
    moran: { moran_i: 0.4120, z_score: 2.56, p_value: 0.0105 },
    densityPeak: '黄浦区-徐汇区',
    densityIntensity: '0.95',
    trendGrowth: '12.3',
    trendAvg: '2.46'
  },
  '广东省': {
    metrics: [
      { title: 'Moran\'s I', value: '0.5234', desc: '强正相关', color: '#00ff88' },
      { title: '热点区域', value: '6个', desc: '珠三角集聚', color: '#F56C6C' },
      { title: '冷点区域', value: '3个', desc: '粤北分散', color: '#409EFF' },
      { title: '集聚强度', value: '高', desc: '双核驱动', color: '#ffcc00' }
    ],
    hotspot: { hh: 6, ll: 3, hl: 2, lh: 1 },
    moran: { moran_i: 0.5234, z_score: 3.89, p_value: 0.0001 },
    densityPeak: '广州-深圳轴线',
    densityIntensity: '0.87',
    trendGrowth: '22.1',
    trendAvg: '4.42'
  },
  '西藏自治区': {
    metrics: [
      { title: 'Moran\'s I', value: '0.1256', desc: '弱正相关', color: '#E6A23C' },
      { title: '热点区域', value: '1个', desc: '拉萨单点', color: '#F56C6C' },
      { title: '冷点区域', value: '5个', desc: '牧区分散', color: '#409EFF' },
      { title: '集聚强度', value: '低', desc: '地广人稀', color: '#909399' }
    ],
    hotspot: { hh: 1, ll: 5, hl: 0, lh: 1 },
    moran: { moran_i: 0.1256, z_score: 0.86, p_value: 0.389 },
    densityPeak: '拉萨市',
    densityIntensity: '0.45',
    trendGrowth: '5.8',
    trendAvg: '1.16'
  }
}

const currentMetrics = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.metrics
})

const hotspotStats = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.hotspot
})

const moranStats = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.moran
})

const densityPeak = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.densityPeak
})

const densityIntensity = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.densityIntensity
})

const trendGrowth = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.trendGrowth
})

const trendAvg = computed(() => {
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  return data.trendAvg
})

const currentRegionName = computed(() => filterRegion.value || '全国')
const resourceTypeLabel = computed(() => {
  const labels = { hospitals: '医院', beds: '床位', doctors: '医师' }
  return labels[resourceType.value]
})

const moranSignificance = computed(() => moranStats.value.p_value < 0.05 ? 'success' : 'info')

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

// 空间分析表格数据
const spatialTableData = computed(() => {
  const region = filterRegion.value || '全国'
  const baseData = [
    { region: '北京市', hotspot_type: '高-高聚类', gi_score: 2.85, moran_i: 0.42, density: 0.92, trend: 0.085, significance: '显著' },
    { region: '上海市', hotspot_type: '高-高聚类', gi_score: 2.56, moran_i: 0.38, density: 0.89, trend: 0.072, significance: '显著' },
    { region: '广东省', hotspot_type: '高-高聚类', gi_score: 2.34, moran_i: 0.45, density: 0.87, trend: 0.098, significance: '显著' },
    { region: '江苏省', hotspot_type: '高-高聚类', gi_score: 1.98, moran_i: 0.35, density: 0.78, trend: 0.065, significance: '显著' },
    { region: '浙江省', hotspot_type: '高-高聚类', gi_score: 1.85, moran_i: 0.32, density: 0.75, trend: 0.058, significance: '显著' },
    { region: '山东省', hotspot_type: '不显著', gi_score: 0.85, moran_i: 0.15, density: 0.68, trend: 0.042, significance: '不显著' },
    { region: '四川省', hotspot_type: '不显著', gi_score: 0.45, moran_i: 0.08, density: 0.62, trend: 0.038, significance: '不显著' },
    { region: '河南省', hotspot_type: '不显著', gi_score: 0.32, moran_i: 0.05, density: 0.58, trend: 0.035, significance: '不显著' },
    { region: '陕西省', hotspot_type: '低-高异常', gi_score: -1.25, moran_i: -0.12, density: 0.48, trend: 0.028, significance: '不显著' },
    { region: '云南省', hotspot_type: '低-低聚类', gi_score: -2.15, moran_i: -0.28, density: 0.35, trend: 0.018, significance: '显著' },
    { region: '贵州省', hotspot_type: '低-低聚类', gi_score: -2.08, moran_i: -0.25, density: 0.38, trend: 0.022, significance: '显著' },
    { region: '西藏自治区', hotspot_type: '低-低聚类', gi_score: -2.56, moran_i: -0.35, density: 0.15, trend: 0.012, significance: '显著' }
  ]
  
  if (region === '全国') return baseData
  return baseData.filter(item => {
    if (region === '北京市' || region === '上海市' || region === '广东省') {
      return item.region === region || item.hotspot_type === '高-高聚类'
    }
    return item.region === region || item.hotspot_type === '低-低聚类'
  }).slice(0, 6)
})

const getHotspotTagType = (type) => {
  const types = {
    '高-高聚类': 'danger',
    '低-低聚类': 'primary',
    '高-低异常': 'warning',
    '低-高异常': 'success',
    '不显著': 'info'
  }
  return types[type] || 'info'
}

const hotspotChart = ref(null)
const trendChart = ref(null)
const densityChart = ref(null)
const scatterChart = ref(null)

let charts = {}

const updateAnalysis = () => {
  initHotspotChart()
  initTrendChart()
  initDensityChart()
  initScatterChart()
}

const initHotspotChart = () => {
  if (!charts.hotspot) charts.hotspot = echarts.init(hotspotChart.value)
  const data = regionDataMap[filterRegion.value] || regionDataMap['']
  const hs = data.hotspot
  
  charts.hotspot.setOption({
    tooltip: { 
      trigger: 'item',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    legend: { 
      bottom: 0,
      textStyle: { color: 'rgba(255,255,255,0.7)' },
      itemWidth: 12,
      itemHeight: 12
    },
    series: [{
      type: 'pie',
      radius: ['35%', '65%'],
      center: ['50%', '45%'],
      label: { show: true, color: '#fff', fontSize: 11 },
      data: [
        { value: hs.hh, name: '高-高聚类', itemStyle: { color: '#F56C6C' } },
        { value: hs.ll, name: '低-低聚类', itemStyle: { color: '#409EFF' } },
        { value: hs.hl, name: '高-低异常', itemStyle: { color: '#E6A23C' } },
        { value: hs.lh, name: '低-高异常', itemStyle: { color: '#67C23A' } },
        { value: Math.max(2, 15 - hs.hh - hs.ll - hs.hl - hs.lh), name: '不显著', itemStyle: { color: '#909399' } }
      ]
    }]
  })
}

const initTrendChart = () => {
  if (!charts.trend) charts.trend = echarts.init(trendChart.value)
  
  const resourceData = {
    hospitals: {
      '全国': [35420, 36200, 37100, 38000, 38900],
      '北京市': [650, 665, 680, 695, 710],
      '上海市': [520, 535, 550, 565, 580],
      '广东省': [1680, 1720, 1780, 1840, 1900],
      '西藏自治区': [55, 58, 60, 62, 65]
    },
    beds: {
      '全国': [880, 895, 912, 928, 945],
      '北京市': [125, 128, 132, 136, 140],
      '上海市': [98, 101, 104, 107, 110],
      '广东省': [520, 535, 552, 570, 588],
      '西藏自治区': [12, 12.5, 13, 13.5, 14]
    },
    doctors: {
      '全国': [386, 398, 410, 419, 428],
      '北京市': [85, 87.5, 90, 92.5, 95],
      '上海市': [72, 74, 76, 78, 80],
      '广东省': [380, 392, 405, 418, 430],
      '西藏自治区': [2.5, 2.6, 2.7, 2.8, 2.9]
    }
  }
  
  const currentData = resourceData[resourceType.value]
  const regionKey = filterRegion.value || '全国'
  const data = currentData[regionKey] || currentData['全国']
  const unit = resourceType.value === 'hospitals' ? '家' : resourceType.value === 'beds' ? '万张' : '万人'
  
  charts.trend.setOption({
    tooltip: { 
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' },
      formatter: (params) => {
        return `${params[0].axisValue}年<br/>${params[0].value} ${unit}`
      }
    },
    grid: { top: 30, bottom: 30, left: 50, right: 20 },
    xAxis: { 
      type: 'category', 
      data: ['2019', '2020', '2021', '2022', '2023'],
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 11 }
    },
    yAxis: { 
      type: 'value',
      name: unit,
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 10 },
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
      itemStyle: { color: '#00d4ff' },
      symbol: 'circle',
      symbolSize: 6
    }]
  })
}

const initDensityChart = () => {
  if (!charts.density) charts.density = echarts.init(densityChart.value)
  
  const region = filterRegion.value || '全国'
  const densityData = {
    '全国': [0.12, 0.18, 0.25, 0.32, 0.38, 0.42, 0.48, 0.55, 0.62, 0.68, 0.75, 0.82, 0.88, 0.92, 0.98],
    '北京市': [0.45, 0.52, 0.68, 0.85, 0.92, 0.88, 0.75, 0.62, 0.48, 0.35, 0.22, 0.15, 0.08, 0.05, 0.02],
    '上海市': [0.38, 0.45, 0.62, 0.78, 0.95, 0.90, 0.82, 0.68, 0.52, 0.38, 0.25, 0.18, 0.12, 0.08, 0.05],
    '广东省': [0.25, 0.32, 0.42, 0.55, 0.72, 0.85, 0.92, 0.88, 0.78, 0.65, 0.52, 0.42, 0.32, 0.22, 0.15],
    '西藏自治区': [0.02, 0.05, 0.08, 0.12, 0.18, 0.28, 0.45, 0.38, 0.25, 0.15, 0.08, 0.05, 0.03, 0.02, 0.01]
  }
  
  const data = densityData[region] || densityData['全国']
  
  charts.density.setOption({
    tooltip: { 
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    grid: { top: 20, right: 20, bottom: 30, left: 50 },
    xAxis: { 
      type: 'category',
      data: ['0-10km', '10-20km', '20-30km', '30-40km', '40-50km', '50-60km', '60-70km', '70-80km', '80-90km', '90-100km', '100-120km', '120-150km', '150-200km', '200-300km', '300km+'],
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 9, rotate: 30 }
    },
    yAxis: { 
      type: 'value',
      name: '密度',
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 10 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 10 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [{
      type: 'bar',
      data,
      itemStyle: {
        color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
          { offset: 0, color: '#00d4ff' },
          { offset: 1, color: '#0077ff' }
        ])
      },
      barWidth: '70%'
    }]
  })
}

const initScatterChart = () => {
  if (!charts.scatter) charts.scatter = echarts.init(scatterChart.value)
  
  const region = filterRegion.value || '全国'
  const scatterData = {
    '全国': () => {
      const data = []
      for (let i = 0; i < 100; i++) {
        const x = Math.random() * 10 - 5
        const y = x * 0.45 + Math.random() * 3 - 1.5
        data.push([x, y])
      }
      return data
    },
    '北京市': () => {
      const data = []
      for (let i = 0; i < 50; i++) {
        const x = Math.random() * 6 - 3
        const y = x * 0.38 + Math.random() * 2 - 1
        data.push([x, y])
      }
      return data
    },
    '西藏自治区': () => {
      const data = []
      for (let i = 0; i < 30; i++) {
        const x = Math.random() * 8 - 4
        const y = x * 0.13 + Math.random() * 4 - 2
        data.push([x, y])
      }
      return data
    }
  }
  
  const data = (scatterData[region] || scatterData['全国'])()
  
  charts.scatter.setOption({
    grid: { top: 15, right: 15, bottom: 25, left: 35 },
    xAxis: { 
      name: '标准化值',
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 9 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 9 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    yAxis: { 
      name: '空间滞后',
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 9 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 9 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [{
      type: 'scatter',
      data,
      symbolSize: 6,
      itemStyle: { color: '#00d4ff', opacity: 0.5 }
    }, {
      type: 'line',
      data: [[-5, -2.25], [5, 2.25]],
      lineStyle: { color: '#F56C6C', type: 'dashed', width: 1 },
      symbol: 'none'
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

.spatial-container {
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
  padding: 12px;
  text-align: center;
  position: relative;
}

.metric-title {
  font-size: 11px;
  color: var(--tech-text-muted);
  margin-bottom: 4px;
}

.metric-value {
  font-size: 24px;
  font-weight: bold;
  margin-bottom: 2px;
  text-shadow: 0 0 8px rgba(0, 212, 255, 0.3);
}

.metric-desc {
  font-size: 10px;
  color: var(--tech-text-muted);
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

.tech-tag.info {
  background: rgba(255, 255, 255, 0.1);
  color: var(--tech-text-muted);
}

.chart-container {
  height: 200px;
}

/* 图表摘要 */
.chart-summary, .trend-summary, .density-summary {
  display: flex;
  gap: 16px;
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid rgba(0, 212, 255, 0.15);
  font-size: 11px;
}

.summary-item {
  color: var(--tech-text-secondary);
}

.summary-item strong {
  color: var(--tech-cyan);
  margin-left: 4px;
}

.dot {
  display: inline-block;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  margin-right: 4px;
}

.dot.red { background: #F56C6C; }
.dot.blue { background: #409EFF; }
.dot.yellow { background: #E6A23C; }

/* Moran分析 */
.moran-panel {
  display: flex;
  gap: 12px;
}

.moran-main {
  flex: 0 0 140px;
}

.moran-value {
  text-align: center;
  margin-bottom: 12px;
}

.value-label {
  font-size: 11px;
  color: var(--tech-text-muted);
  margin-bottom: 4px;
}

.value-number {
  font-size: 28px;
  font-weight: bold;
}

.value-number.positive {
  color: var(--tech-green);
}

.value-number.negative {
  color: var(--tech-red);
}

.value-number.random {
  color: var(--tech-text-muted);
}

.moran-details.compact {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.detail-item {
  display: flex;
  justify-content: space-between;
  font-size: 11px;
  color: var(--tech-text-secondary);
}

.detail-item strong {
  color: var(--tech-text-primary);
}

.scatter-chart {
  flex: 1;
  height: 180px;
}

/* 数据表格行 */
.data-table-row {
  margin-bottom: 12px;
}

.full-width {
  width: 100%;
}

/* 技术表格 */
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

.up {
  color: var(--tech-green);
}

.down {
  color: var(--tech-red);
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
