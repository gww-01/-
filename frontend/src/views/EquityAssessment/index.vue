<template>
  <div class="equity-container">
    <h1 class="page-title">公平性评估</h1>
    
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
        <span class="filter-label">资源类型</span>
        <el-radio-group v-model="resourceType" size="small" @change="updateAnalysis">
          <el-radio-button label="doctors">医师</el-radio-button>
          <el-radio-button label="beds">床位</el-radio-button>
          <el-radio-button label="hospitals">医院</el-radio-button>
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
    
    <!-- 指标概览 -->
    <div class="metrics-row compact">
      <div class="metric-card tech-card" :class="getGiniClass">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="metric-title">基尼系数</div>
        <div class="metric-value">{{ summary.gini.toFixed(3) }}</div>
        <div class="metric-desc">{{ getGiniDesc }}</div>
      </div>
      
      <div class="metric-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="metric-title">泰尔指数</div>
        <div class="metric-value">{{ summary.theil.toFixed(4) }}</div>
        <div class="metric-desc">区域差异程度</div>
      </div>
      
      <div class="metric-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="metric-title">莫兰指数</div>
        <div class="metric-value">{{ summary.moran.toFixed(4) }}</div>
        <div class="metric-desc">{{ getMoranDesc }}</div>
      </div>
      
      <div class="metric-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="metric-title">变异系数</div>
        <div class="metric-value">{{ summary.cv.toFixed(3) }}</div>
        <div class="metric-desc">离散程度</div>
      </div>
    </div>
    
    <!-- 图表区域 -->
    <div class="charts-row compact">
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 洛伦兹曲线</span>
          <span class="tech-tag cyan">{{ resourceTypeLabel }}</span>
        </div>
        <div ref="lorenzChart" class="chart-container"></div>
        <div class="lorenz-summary">
          <span>曲线越接近对角线，公平性越好</span>
          <span>当前: <strong>{{ getGiniDesc }}</strong></span>
        </div>
      </div>
      
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 基尼系数对比</span>
          <span class="tech-tag green">{{ analysisDimensionLabel }}</span>
        </div>
        <div ref="giniChart" class="chart-container"></div>
        <div class="gini-summary">
          <span><i class="dot green"></i><0.3: 公平</span>
          <span><i class="dot yellow"></i>0.3-0.4: 较公平</span>
          <span><i class="dot red"></i>>0.4: 不公平</span>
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
          <span class="tech-title">{{ currentRegionName }} - 泰尔指数分解</span>
          <span class="tech-tag purple">区域分解</span>
        </div>
        <div ref="theilChart" class="chart-container"></div>
        <div class="theil-explanation">
          <p><strong style="color: var(--tech-cyan);">区域间差异:</strong> {{ theilBetween }}%</p>
          <p><strong style="color: var(--tech-green);">区域内差异:</strong> {{ theilWithin }}%</p>
        </div>
      </div>
      
      <div class="chart-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        <div class="card-header">
          <span class="tech-title">{{ currentRegionName }} - 公平性排名</span>
          <span class="tech-tag">TOP10</span>
        </div>
        <div class="ranking-list compact">
          <div class="ranking-item" v-for="(item, index) in equityRanking" :key="index">
            <div class="rank-num" :class="getRankClass(index)">{{ index + 1 }}</div>
            <div class="rank-info">
              <div class="rank-name">{{ item.region_name }}</div>
              <div class="rank-gini">基尼系数: {{ item.gini_coefficient.toFixed(3) }}</div>
            </div>
            <div class="rank-tag" :class="getEquityLevel(item.gini_coefficient).type">
              {{ getEquityLevel(item.gini_coefficient).label }}
            </div>
          </div>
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
          <span class="tech-title">{{ currentRegionName }} - 公平性指标详细数据</span>
        </div>
        <el-table :data="equityTableData" size="small" class="tech-table" :max-height="250">
          <el-table-column prop="region" label="地区" width="120" />
          <el-table-column prop="gini" label="基尼系数" width="100">
            <template #default="scope">
              <span :style="{ color: scope.row.gini < 0.3 ? '#67C23A' : scope.row.gini < 0.4 ? '#E6A23C' : '#F56C6C' }">{{ scope.row.gini.toFixed(3) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="theil" label="泰尔指数" width="100" />
          <el-table-column prop="moran" label="莫兰指数" width="100" />
          <el-table-column prop="cv" label="变异系数" width="100" />
          <el-table-column prop="hpi" label="健康绩效" width="100">
            <template #default="scope">
              <span :class="scope.row.hpi > 0.8 ? 'good' : 'warning'">{{ scope.row.hpi.toFixed(3) }}</span>
            </template>
          </el-table-column>
          <el-table-column prop="equity_level" label="公平等级" width="100">
            <template #default="scope">
              <el-tag :type="getEquityTagType(scope.row.equity_level)" size="small">{{ scope.row.equity_level }}</el-tag>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import { Download } from '@element-plus/icons-vue'

const filterYear = ref('2023')
const filterRegion = ref('')
const resourceType = ref('doctors')
const analysisDimension = ref('province')

const downloadReport = () => {
  alert(`正在生成${currentRegionName.value}公平性评估报告...`)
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
    summary: { gini: 0.285, theil: 0.1256, moran: 0.4523, cv: 0.325 },
    theil: { between: 65, within: 35 },
    ranking: [
      { region_name: '北京市', gini_coefficient: 0.185 },
      { region_name: '上海市', gini_coefficient: 0.192 },
      { region_name: '浙江省', gini_coefficient: 0.215 },
      { region_name: '江苏省', gini_coefficient: 0.228 },
      { region_name: '福建省', gini_coefficient: 0.235 },
      { region_name: '广东省', gini_coefficient: 0.242 },
      { region_name: '山东省', gini_coefficient: 0.258 },
      { region_name: '辽宁省', gini_coefficient: 0.265 },
      { region_name: '湖北省', gini_coefficient: 0.278 },
      { region_name: '四川省', gini_coefficient: 0.285 }
    ]
  },
  '北京市': {
    summary: { gini: 0.185, theil: 0.0852, moran: 0.3856, cv: 0.215 },
    theil: { between: 45, within: 55 },
    ranking: [
      { region_name: '东城区', gini_coefficient: 0.125 },
      { region_name: '西城区', gini_coefficient: 0.132 },
      { region_name: '海淀区', gini_coefficient: 0.158 },
      { region_name: '朝阳区', gini_coefficient: 0.165 },
      { region_name: '丰台区', gini_coefficient: 0.185 },
      { region_name: '石景山区', gini_coefficient: 0.192 },
      { region_name: '通州区', gini_coefficient: 0.215 },
      { region_name: '昌平区', gini_coefficient: 0.228 },
      { region_name: '大兴区', gini_coefficient: 0.235 },
      { region_name: '房山区', gini_coefficient: 0.242 }
    ]
  },
  '西藏自治区': {
    summary: { gini: 0.425, theil: 0.2856, moran: 0.1256, cv: 0.685 },
    theil: { between: 85, within: 15 },
    ranking: [
      { region_name: '城关区', gini_coefficient: 0.285 },
      { region_name: '堆龙德庆区', gini_coefficient: 0.325 },
      { region_name: '达孜区', gini_coefficient: 0.385 },
      { region_name: '林周县', gini_coefficient: 0.425 },
      { region_name: '当雄县', gini_coefficient: 0.465 },
      { region_name: '尼木县', gini_coefficient: 0.485 },
      { region_name: '曲水县', gini_coefficient: 0.505 },
      { region_name: '墨竹工卡县', gini_coefficient: 0.525 }
    ]
  }
}

const currentData = computed(() => regionDataMap[filterRegion.value] || regionDataMap[''])
const summary = computed(() => currentData.value.summary)
const equityRanking = computed(() => currentData.value.ranking)
const theilBetween = computed(() => currentData.value.theil.between)
const theilWithin = computed(() => currentData.value.theil.within)

const currentRegionName = computed(() => filterRegion.value || '全国')
const resourceTypeLabel = computed(() => {
  const labels = { doctors: '医师', beds: '床位', hospitals: '医院' }
  return labels[resourceType.value]
})
const analysisDimensionLabel = computed(() => {
  const labels = { province: '省域对比', region: '东中西对比', urban_rural: '城乡对比' }
  return labels[analysisDimension.value]
})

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

const getRankClass = (index) => {
  if (index === 0) return 'top1'
  if (index === 1) return 'top2'
  if (index === 2) return 'top3'
  return ''
}

const getEquityLevel = (gini) => {
  if (gini < 0.25) return { type: 'excellent', label: '优秀' }
  if (gini < 0.3) return { type: 'good', label: '良好' }
  if (gini < 0.35) return { type: 'normal', label: '一般' }
  return { type: 'poor', label: '需改善' }
}

const getEquityTagType = (level) => {
  const types = { '优秀': 'success', '良好': '', '一般': 'warning', '需改善': 'danger' }
  return types[level] || ''
}

// 表格数据
const equityTableData = computed(() => {
  const region = filterRegion.value
  if (region === '北京市') {
    return [
      { region: '东城区', gini: 0.125, theil: 0.052, moran: 0.325, cv: 0.185, hpi: 0.925, equity_level: '优秀' },
      { region: '西城区', gini: 0.132, theil: 0.058, moran: 0.315, cv: 0.192, hpi: 0.912, equity_level: '优秀' },
      { region: '海淀区', gini: 0.158, theil: 0.072, moran: 0.385, cv: 0.225, hpi: 0.875, equity_level: '良好' },
      { region: '朝阳区', gini: 0.165, theil: 0.078, moran: 0.395, cv: 0.235, hpi: 0.858, equity_level: '良好' },
      { region: '丰台区', gini: 0.185, theil: 0.095, moran: 0.425, cv: 0.265, hpi: 0.825, equity_level: '良好' },
      { region: '通州区', gini: 0.215, theil: 0.125, moran: 0.465, cv: 0.325, hpi: 0.785, equity_level: '一般' }
    ]
  } else if (region === '西藏自治区') {
    return [
      { region: '城关区', gini: 0.285, theil: 0.185, moran: 0.225, cv: 0.425, hpi: 0.685, equity_level: '一般' },
      { region: '堆龙德庆区', gini: 0.325, theil: 0.225, moran: 0.185, cv: 0.525, hpi: 0.625, equity_level: '需改善' },
      { region: '达孜区', gini: 0.385, theil: 0.285, moran: 0.125, cv: 0.625, hpi: 0.525, equity_level: '需改善' },
      { region: '林周县', gini: 0.425, theil: 0.325, moran: 0.085, cv: 0.725, hpi: 0.425, equity_level: '需改善' },
      { region: '当雄县', gini: 0.465, theil: 0.385, moran: 0.065, cv: 0.825, hpi: 0.325, equity_level: '需改善' }
    ]
  }
  // 默认全国数据
  return [
    { region: '北京市', gini: 0.185, theil: 0.085, moran: 0.385, cv: 0.215, hpi: 0.925, equity_level: '优秀' },
    { region: '上海市', gini: 0.192, theil: 0.092, moran: 0.412, cv: 0.228, hpi: 0.912, equity_level: '优秀' },
    { region: '浙江省', gini: 0.215, theil: 0.115, moran: 0.425, cv: 0.265, hpi: 0.875, equity_level: '良好' },
    { region: '江苏省', gini: 0.228, theil: 0.128, moran: 0.435, cv: 0.285, hpi: 0.858, equity_level: '良好' },
    { region: '广东省', gini: 0.242, theil: 0.142, moran: 0.452, cv: 0.315, hpi: 0.825, equity_level: '良好' },
    { region: '四川省', gini: 0.285, theil: 0.185, moran: 0.325, cv: 0.425, hpi: 0.725, equity_level: '一般' },
    { region: '云南省', gini: 0.325, theil: 0.225, moran: 0.285, cv: 0.525, hpi: 0.625, equity_level: '需改善' },
    { region: '贵州省', gini: 0.342, theil: 0.242, moran: 0.265, cv: 0.565, hpi: 0.585, equity_level: '需改善' },
    { region: '甘肃省', gini: 0.365, theil: 0.265, moran: 0.225, cv: 0.625, hpi: 0.525, equity_level: '需改善' },
    { region: '西藏自治区', gini: 0.425, theil: 0.325, moran: 0.125, cv: 0.785, hpi: 0.385, equity_level: '需改善' }
  ]
})

const lorenzChart = ref(null)
const giniChart = ref(null)
const theilChart = ref(null)
let charts = {}

const updateAnalysis = () => {
  initLorenzChart()
  initGiniChart()
  initTheilChart()
}

const initLorenzChart = () => {
  if (!charts.lorenz) charts.lorenz = echarts.init(lorenzChart.value)
  
  const gini = summary.value.gini
  const data = []
  for (let i = 0; i <= 100; i++) {
    const x = i / 100
    const y = Math.pow(x, 1 + gini * 2)
    data.push([x, y])
  }
  
  charts.lorenz.setOption({
    tooltip: { 
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    legend: { 
      data: ['洛伦兹曲线', '绝对平等线'], 
      bottom: 0,
      textStyle: { color: 'rgba(255,255,255,0.7)', fontSize: 10 },
      itemWidth: 12,
      itemHeight: 12
    },
    grid: { top: 20, bottom: 30, left: 45, right: 20 },
    xAxis: {
      type: 'value',
      name: '人口累计',
      min: 0,
      max: 1,
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 9 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 9 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    yAxis: {
      type: 'value',
      name: '资源累计',
      min: 0,
      max: 1,
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 9 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 9 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [
      {
        name: '洛伦兹曲线',
        type: 'line',
        data,
        smooth: true,
        areaStyle: { 
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(0, 212, 255, 0.3)' },
            { offset: 1, color: 'rgba(0, 212, 255, 0)' }
          ])
        },
        lineStyle: { color: '#00d4ff', width: 2 }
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

const initGiniChart = () => {
  if (!charts.gini) charts.gini = echarts.init(giniChart.value)
  
  const region = filterRegion.value || '全国'
  const giniData = {
    '全国': {
      categories: ['西藏', '青海', '贵州', '云南', '甘肃', '新疆', '广西', '江西', '安徽', '四川'].reverse(),
      values: [0.52, 0.48, 0.45, 0.42, 0.40, 0.38, 0.36, 0.34, 0.32, 0.30].reverse()
    },
    '北京市': {
      categories: ['房山区', '大兴区', '昌平区', '通州区', '石景山区', '丰台区', '朝阳区', '海淀区', '西城区', '东城区'].reverse(),
      values: [0.242, 0.235, 0.228, 0.215, 0.192, 0.185, 0.165, 0.158, 0.132, 0.125].reverse()
    },
    '西藏自治区': {
      categories: ['墨竹工卡县', '曲水县', '尼木县', '当雄县', '林周县', '达孜区', '堆龙德庆区', '城关区'].reverse(),
      values: [0.525, 0.505, 0.485, 0.465, 0.425, 0.385, 0.325, 0.285].reverse()
    }
  }
  
  const data = giniData[region] || giniData['全国']
  
  charts.gini.setOption({
    tooltip: { 
      trigger: 'axis', 
      axisPointer: { type: 'shadow' },
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    grid: { top: 20, bottom: 20, left: 80, right: 20 },
    xAxis: { 
      type: 'value', 
      max: 0.6,
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 10 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    yAxis: {
      type: 'category',
      data: data.categories,
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.8)', fontSize: 10 }
    },
    series: [{
      type: 'bar',
      data: data.values.map(v => ({
        value: v,
        itemStyle: {
          color: v < 0.3 ? '#67C23A' : v < 0.4 ? '#E6A23C' : '#F56C6C'
        }
      })),
      barWidth: '60%',
      label: { show: true, position: 'right', color: '#fff', fontSize: 10, formatter: '{c}' }
    }]
  })
}

const initTheilChart = () => {
  if (!charts.theil) charts.theil = echarts.init(theilChart.value)
  
  const region = filterRegion.value || '全国'
  const theilData = {
    '全国': {
      categories: ['北京', '上海', '广东', '江苏', '浙江', '山东', '四川', '河南'],
      between: [0.08, 0.07, 0.12, 0.10, 0.09, 0.11, 0.15, 0.14],
      within: [0.05, 0.04, 0.08, 0.07, 0.06, 0.08, 0.10, 0.09]
    },
    '北京市': {
      categories: ['东城', '西城', '海淀', '朝阳', '丰台', '通州', '昌平', '大兴'],
      between: [0.03, 0.02, 0.05, 0.04, 0.06, 0.08, 0.10, 0.09],
      within: [0.02, 0.02, 0.03, 0.03, 0.04, 0.05, 0.06, 0.06]
    },
    '西藏自治区': {
      categories: ['城关', '堆龙德庆', '达孜', '林周', '当雄', '尼木', '曲水', '墨竹工卡'],
      between: [0.02, 0.05, 0.08, 0.12, 0.15, 0.18, 0.20, 0.22],
      within: [0.01, 0.02, 0.03, 0.05, 0.06, 0.07, 0.08, 0.09]
    }
  }
  
  const data = theilData[region] || theilData['全国']
  
  charts.theil.setOption({
    tooltip: { 
      trigger: 'axis', 
      axisPointer: { type: 'shadow' },
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    legend: { 
      data: ['区域间差异', '区域内差异'], 
      bottom: 0,
      textStyle: { color: 'rgba(255,255,255,0.7)', fontSize: 10 },
      itemWidth: 12,
      itemHeight: 12
    },
    grid: { top: 20, bottom: 30, left: 60, right: 20 },
    xAxis: {
      type: 'category',
      data: data.categories,
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 9 }
    },
    yAxis: { 
      type: 'value', 
      name: '泰尔指数',
      nameTextStyle: { color: 'rgba(255,255,255,0.5)', fontSize: 9 },
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)', fontSize: 10 },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [
      {
        name: '区域间差异',
        type: 'bar',
        stack: 'total',
        data: data.between,
        itemStyle: { color: '#00d4ff' },
        barWidth: '50%'
      },
      {
        name: '区域内差异',
        type: 'bar',
        stack: 'total',
        data: data.within,
        itemStyle: { color: '#00ff88' },
        barWidth: '50%'
      }
    ]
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

.equity-container {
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

.metric-card.good {
  border-color: rgba(0, 255, 136, 0.5);
}

.metric-card.good .metric-value {
  color: var(--tech-green);
}

.metric-card.warning {
  border-color: rgba(255, 204, 0, 0.5);
}

.metric-card.warning .metric-value {
  color: var(--tech-yellow);
}

.metric-card.danger {
  border-color: rgba(255, 51, 102, 0.5);
}

.metric-card.danger .metric-value {
  color: var(--tech-red);
}

.metric-title {
  font-size: 11px;
  color: var(--tech-text-muted);
  margin-bottom: 4px;
}

.metric-value {
  font-size: 24px;
  font-weight: bold;
  color: var(--tech-cyan);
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

.chart-container {
  height: 200px;
}

/* 洛伦兹摘要 */
.lorenz-summary {
  display: flex;
  justify-content: space-between;
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid rgba(0, 212, 255, 0.15);
  font-size: 11px;
  color: var(--tech-text-secondary);
}

.lorenz-summary strong {
  color: var(--tech-cyan);
}

/* 基尼摘要 */
.gini-summary {
  display: flex;
  gap: 12px;
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid rgba(0, 212, 255, 0.15);
  font-size: 10px;
}

.dot {
  display: inline-block;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  margin-right: 4px;
}

.dot.green { background: #67C23A; }
.dot.yellow { background: #E6A23C; }
.dot.red { background: #F56C6C; }

/* 泰尔说明 */
.theil-explanation {
  margin-top: 8px;
  padding: 8px;
  background: rgba(0, 0, 0, 0.2);
  border-radius: 4px;
}

.theil-explanation p {
  margin: 3px 0;
  color: var(--tech-text-secondary);
  font-size: 11px;
}

/* 排名列表 */
.ranking-list.compact {
  max-height: 220px;
  overflow-y: auto;
}

.ranking-item {
  display: flex;
  align-items: center;
  padding: 6px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  transition: all 0.3s ease;
}

.ranking-item:hover {
  background: rgba(0, 212, 255, 0.05);
}

.rank-num {
  width: 22px;
  height: 22px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: bold;
  font-size: 11px;
  margin-right: 8px;
  background: rgba(255, 255, 255, 0.1);
  color: var(--tech-text-secondary);
}

.rank-num.top1 {
  background: rgba(255, 215, 0, 0.2);
  color: #ffd700;
}

.rank-num.top2 {
  background: rgba(192, 192, 192, 0.2);
  color: #c0c0c0;
}

.rank-num.top3 {
  background: rgba(205, 127, 50, 0.2);
  color: #cd7f32;
}

.rank-info {
  flex: 1;
}

.rank-name {
  color: var(--tech-text-primary);
  font-size: 12px;
  margin-bottom: 1px;
}

.rank-gini {
  color: var(--tech-text-muted);
  font-size: 10px;
}

.rank-tag {
  padding: 1px 8px;
  border-radius: 3px;
  font-size: 10px;
}

.rank-tag.excellent {
  background: rgba(0, 255, 136, 0.2);
  color: var(--tech-green);
  border: 1px solid var(--tech-green);
}

.rank-tag.good {
  background: rgba(0, 212, 255, 0.2);
  color: var(--tech-cyan);
  border: 1px solid var(--tech-cyan);
}

.rank-tag.normal {
  background: rgba(255, 204, 0, 0.2);
  color: var(--tech-yellow);
  border: 1px solid var(--tech-yellow);
}

.rank-tag.poor {
  background: rgba(255, 51, 102, 0.2);
  color: var(--tech-red);
  border: 1px solid var(--tech-red);
}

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
