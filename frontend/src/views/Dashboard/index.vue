<template>
  <div class="dashboard-container">
    <!-- 筛选条件 -->
    <div class="filter-bar">
      <div class="filter-item">
        <span class="filter-label">年份</span>
        <el-select v-model="filterYear" size="small" class="tech-input">
          <el-option label="2026年" value="2026" />
          <el-option label="2025年" value="2025" />
          <el-option label="2024年" value="2024" />
        </el-select>
      </div>
      <div class="filter-item">
        <span class="filter-label">地区</span>
        <el-select v-model="selectedRegion" size="small" class="tech-input" placeholder="选择省份">
          <el-option label="全国" value="" />
          <el-option v-for="province in allProvinces" :key="province" :label="province" :value="province" />
        </el-select>
      </div>
      <div class="filter-actions">
        <el-button type="primary" size="small" @click="refreshData">
          <el-icon><Refresh /></el-icon>
          刷新数据
        </el-button>
      </div>
    </div>

    <!-- 顶部统计卡片 -->
    <div class="stats-row">
      <div class="stat-card tech-card" v-for="(stat, index) in statsList" :key="index">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="stat-icon" :style="{ background: stat.color }">
          <el-icon><component :is="stat.icon" /></el-icon>
        </div>
        <div class="stat-content">
          <div class="stat-label">{{ stat.label }}</div>
          <div class="stat-value tech-number" :style="{ color: stat.color }">
            {{ stat.value.toLocaleString() }}
            <span class="unit" v-if="stat.unit">{{ stat.unit }}</span>
          </div>
          <div class="stat-trend" v-if="stat.trend">
            <span :class="stat.trend > 0 ? 'up' : 'down'">
              {{ stat.trend > 0 ? '↑' : '↓' }} {{ Math.abs(stat.trend) }}%
            </span>
            <span class="trend-label">较上期</span>
          </div>
        </div>
      </div>
    </div>

    <!-- 中国地图区域 -->
    <div class="map-section">
      <div class="map-container-wrapper">
        <div ref="chinaMap" class="china-map"></div>
        
        <!-- 可折叠侧边栏 -->
        <div class="sidebar" :class="{ collapsed: sidebarCollapsed }">
          <div class="sidebar-toggle" @click="sidebarCollapsed = !sidebarCollapsed">
            <el-icon><component :is="sidebarCollapsed ? 'ArrowLeft' : 'ArrowRight'" /></el-icon>
          </div>
          
          <div class="sidebar-content" v-show="!sidebarCollapsed">
            <div class="sidebar-header">
              <h3>{{ selectedProvince ? selectedProvince.name : '全国概览' }}</h3>
            </div>
            
            <div class="province-data">
              <div class="data-card" v-for="(item, index) in provinceDataCards" :key="index">
                <div class="data-icon" :style="{ background: item.color }">
                  <el-icon><component :is="item.icon" /></el-icon>
                </div>
                <div class="data-info">
                  <div class="data-label">{{ item.label }}</div>
                  <div class="data-value" :style="{ color: item.color }">
                    {{ item.value.toLocaleString() }}
                    <span class="unit" v-if="item.unit">{{ item.unit }}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
          
          <div class="sidebar-collapsed-title" v-show="sidebarCollapsed">
            <span>省份数据</span>
          </div>
        </div>
      </div>
    </div>

    <!-- 中间图表区域 -->
    <div class="charts-row">
      <!-- 左侧趋势图 -->
      <div class="chart-panel tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="panel-header">
          <div class="tech-title">资源趋势变化</div>
          <div class="panel-tools">
            <span class="tech-tag cyan">近5年</span>
          </div>
        </div>
        <div ref="trendChart" class="chart-content"></div>
      </div>

      <!-- 右侧排名图 -->
      <div class="chart-panel tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="panel-header">
          <div class="tech-title">区域排名 TOP10</div>
          <div class="panel-tools">
            <span class="tech-tag green">每千人口医师数</span>
          </div>
        </div>
        <div ref="rankingChart" class="chart-content"></div>
      </div>
    </div>

    </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import * as echarts from 'echarts'
import chinaGeoJson from '@/../public/china.json'
import { 
  OfficeBuilding, FirstAidKit, User, Warning,
  TrendCharts, Location, DataLine, MapLocation, ArrowLeft, ArrowRight, CircleCheck, Refresh
} from '@element-plus/icons-vue'
import { dashboardApi } from '@/api'

// 统计数据
const statsList = ref([
  { 
    label: '医疗机构总数', 
    value: 35420, 
    unit: '家',
    icon: OfficeBuilding, 
    color: '#00d4ff',
    trend: 5.2
  },
  { 
    label: '床位总数', 
    value: 945000, 
    unit: '张',
    icon: FirstAidKit, 
    color: '#00ff88',
    trend: 3.8
  },
  { 
    label: '医师总数', 
    value: 428000, 
    unit: '人',
    icon: User, 
    color: '#ffcc00',
    trend: 4.5
  },
  { 
    label: '医疗荒漠区域', 
    value: 156, 
    unit: '个',
    icon: Warning, 
    color: '#ff3366',
    trend: -2.1
  }
])

// 侧边栏折叠状态
const sidebarCollapsed = ref(false)
const selectedProvince = ref(null)
const filterYear = ref('2026')
const selectedRegion = ref('')
const mapLayer = ref('distribution')

const allProvinces = [
  '北京市', '天津市', '上海市', '重庆市',
  '河北省', '山西省', '辽宁省', '吉林省', '黑龙江省',
  '江苏省', '浙江省', '安徽省', '福建省', '江西省', '山东省',
  '河南省', '湖北省', '湖南省', '广东省', '海南省',
  '四川省', '贵州省', '云南省', '陕西省', '甘肃省', '青海省',
  '内蒙古自治区', '广西壮族自治区', '西藏自治区',
  '宁夏回族自治区', '新疆维吾尔自治区'
]

// 不同等级医院数据
const hospitalLevelData = {
  '全国': { level3: 1580, level2: 9800, level1: 24040 },
  '北京市': { level3: 85, level2: 220, level1: 345 },
  '上海市': { level3: 72, level2: 185, level1: 263 },
  '广东省': { level3: 125, level2: 480, level1: 1075 },
  '江苏省': { level3: 98, level2: 420, level1: 902 },
  '浙江省': { level3: 86, level2: 350, level1: 644 },
  '山东省': { level3: 95, level2: 450, level1: 975 },
  '四川省': { level3: 108, level2: 380, level1: 792 },
  '河南省': { level3: 82, level2: 420, level1: 878 },
  '湖北省': { level3: 78, level2: 280, level1: 562 },
  '湖南省': { level3: 68, level2: 250, level1: 542 },
  '河北省': { level3: 55, level2: 220, level1: 505 },
  '福建省': { level3: 58, level2: 180, level1: 342 },
  '安徽省': { level3: 48, level2: 200, level1: 472 },
  '辽宁省': { level3: 62, level2: 195, level1: 423 },
  '陕西省': { level3: 65, level2: 180, level1: 375 },
  '江西省': { level3: 42, level2: 150, level1: 328 },
  '重庆市': { level3: 48, level2: 140, level1: 292 },
  '黑龙江省': { level3: 58, level2: 165, level1: 357 },
  '山西省': { level3: 45, level2: 135, level1: 300 },
  '云南省': { level3: 52, level2: 145, level1: 253 },
  '广西壮族自治区': { level3: 48, level2: 155, level1: 317 },
  '吉林省': { level3: 55, level2: 120, level1: 245 },
  '贵州省': { level3: 38, level2: 110, level1: 232 },
  '新疆维吾尔自治区': { level3: 42, level2: 105, level1: 203 },
  '内蒙古自治区': { level3: 38, level2: 95, level1: 197 },
  '甘肃省': { level3: 35, level2: 90, level1: 185 },
  '海南省': { level3: 25, level2: 45, level1: 80 },
  '宁夏回族自治区': { level3: 22, level2: 35, level1: 63 },
  '青海省': { level3: 18, level2: 30, level1: 47 },
  '西藏自治区': { level3: 12, level2: 18, level1: 25 }
}

// 全国及各省示例数据
const provinceDataMap = {
  '全国': { beds: 945000, hospitals: 35420, doctorsPer10000: 3.2, nurses: 520000 },
  '北京市': { beds: 125000, hospitals: 650, doctorsPer10000: 58, nurses: 98000 },
  '上海市': { beds: 98000, hospitals: 520, doctorsPer10000: 56, nurses: 76000 },
  '广东省': { beds: 520000, hospitals: 1680, doctorsPer10000: 45, nurses: 410000 },
  '江苏省': { beds: 380000, hospitals: 1420, doctorsPer10000: 47, nurses: 298000 },
  '浙江省': { beds: 290000, hospitals: 1080, doctorsPer10000: 49, nurses: 228000 },
  '山东省': { beds: 420000, hospitals: 1520, doctorsPer10000: 42, nurses: 330000 },
  '四川省': { beds: 350000, hospitals: 1280, doctorsPer10000: 38, nurses: 275000 },
  '河南省': { beds: 380000, hospitals: 1380, doctorsPer10000: 35, nurses: 298000 },
  '湖北省': { beds: 260000, hospitals: 920, doctorsPer10000: 40, nurses: 205000 },
  '湖南省': { beds: 240000, hospitals: 860, doctorsPer10000: 36, nurses: 190000 },
  '河北省': { beds: 220000, hospitals: 780, doctorsPer10000: 35, nurses: 175000 },
  '福建省': { beds: 150000, hospitals: 580, doctorsPer10000: 40, nurses: 118000 },
  '安徽省': { beds: 200000, hospitals: 720, doctorsPer10000: 33, nurses: 158000 },
  '辽宁省': { beds: 190000, hospitals: 680, doctorsPer10000: 38, nurses: 150000 },
  '陕西省': { beds: 170000, hospitals: 620, doctorsPer10000: 36, nurses: 135000 },
  '江西省': { beds: 140000, hospitals: 520, doctorsPer10000: 32, nurses: 110000 },
  '重庆市': { beds: 130000, hospitals: 480, doctorsPer10000: 39, nurses: 102000 },
  '黑龙江省': { beds: 160000, hospitals: 580, doctorsPer10000: 34, nurses: 126000 },
  '山西省': { beds: 130000, hospitals: 480, doctorsPer10000: 33, nurses: 102000 },
  '云南省': { beds: 120000, hospitals: 450, doctorsPer10000: 28, nurses: 95000 },
  '广西壮族自治区': { beds: 140000, hospitals: 520, doctorsPer10000: 30, nurses: 110000 },
  '吉林省': { beds: 110000, hospitals: 420, doctorsPer10000: 35, nurses: 87000 },
  '贵州省': { beds: 100000, hospitals: 380, doctorsPer10000: 26, nurses: 79000 },
  '新疆维吾尔自治区': { beds: 90000, hospitals: 350, doctorsPer10000: 32, nurses: 71000 },
  '内蒙古自治区': { beds: 85000, hospitals: 330, doctorsPer10000: 31, nurses: 67000 },
  '甘肃省': { beds: 80000, hospitals: 310, doctorsPer10000: 27, nurses: 63000 },
  '海南省': { beds: 35000, hospitals: 150, doctorsPer10000: 35, nurses: 28000 },
  '宁夏回族自治区': { beds: 28000, hospitals: 120, doctorsPer10000: 32, nurses: 22000 },
  '青海省': { beds: 22000, hospitals: 95, doctorsPer10000: 29, nurses: 17500 },
  '西藏自治区': { beds: 12000, hospitals: 55, doctorsPer10000: 25, nurses: 9500 }
}

// 计算属性：省份数据卡片
const provinceDataCards = computed(() => {
  const targetName = selectedProvince.value ? selectedProvince.value.name : '全国'
  const levelData = hospitalLevelData[targetName] || hospitalLevelData['全国']
  return [
    { label: '三级医院', value: levelData.level3, unit: '家', icon: OfficeBuilding, color: '#F56C6C' },
    { label: '二级医院', value: levelData.level2, unit: '家', icon: OfficeBuilding, color: '#E6A23C' },
    { label: '一级及以下', value: levelData.level1, unit: '家', icon: OfficeBuilding, color: '#409EFF' },
    { label: '总计', value: levelData.level3 + levelData.level2 + levelData.level1, unit: '家', icon: OfficeBuilding, color: '#00d4ff' }
  ]
})

const chinaMap = ref(null)
const trendChart = ref(null)
const rankingChart = ref(null)
const distributionChart = ref(null)

onMounted(() => {
  initChinaMap()
  initTrendChart()
  initRankingChart()
  initDistributionChart()
})

// 初始化中国地图
const initChinaMap = () => {
  const chart = echarts.init(chinaMap.value)
  
  echarts.registerMap('china', chinaGeoJson)

  const mapData = Object.entries(hospitalLevelData).map(([name, data]) => ({
    name,
    value: (data.level3 + data.level2 + data.level1) || 0
  }));

  const hospitalMarkers = [
    { name: '北京协和医院', coords: [116.4074, 39.9042], level: '三级甲等', beds: 2000 },
    { name: '上海瑞金医院', coords: [121.4737, 31.2304], level: '三级甲等', beds: 1800 },
    { name: '华西医院', coords: [104.0668, 30.5728], level: '三级甲等', beds: 4300 },
    { name: '中山一院', coords: [113.2644, 23.1291], level: '三级甲等', beds: 3200 },
    { name: '武汉同济医院', coords: [114.3054, 30.5928], level: '三级甲等', beds: 3800 },
    { name: '西京医院', coords: [108.9398, 34.3416], level: '三级甲等', beds: 3200 },
    { name: '南京鼓楼医院', coords: [118.7969, 32.0603], level: '三级甲等', beds: 2500 },
    { name: '浙大一院', coords: [120.1551, 30.2741], level: '三级甲等', beds: 2800 },
    { name: '湘雅医院', coords: [112.9388, 28.2282], level: '三级甲等', beds: 3500 },
    { name: '齐鲁医院', coords: [117.0009, 36.6758], level: '三级甲等', beds: 2400 }
  ]

  const getColor = (value) => {
    if (value >= 1000) return '#00ff88'
    if (value >= 500) return '#00d4ff'
    if (value >= 200) return '#ffcc00'
    return '#ff3366'
  }

  const option = {
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' },
      formatter: (params) => {
        if (params.seriesType === 'map') {
          const data = hospitalLevelData[params.name] || hospitalLevelData['全国']
          return `
            <div style="font-weight: bold; margin-bottom: 8px;">${params.name}</div>
            <div>三级医院: ${data.level3 || 0} 家</div>
            <div>二级医院: ${data.level2 || 0} 家</div>
            <div>一级及以下: ${data.level1 || 0} 家</div>
            <div>总计: ${(data.level3 + data.level2 + data.level1) || 0} 家</div>
          `
        } else if (params.seriesType === 'scatter') {
          return `
            <div style="font-weight: bold; margin-bottom: 8px;">${params.data.name}</div>
            <div>等级: ${params.data.level}</div>
            <div>床位数: ${params.data.beds} 张</div>
          `
        }
        return params.name
      }
    },
    legend: {
      show: true,
      orient: 'horizontal',
      bottom: 10,
      left: 'center',
      data: ['三级甲等医院'],
      textStyle: { color: 'rgba(255,255,255,0.8)', fontSize: 12 }
    },
    visualMap: {
      show: false,
      min: 0,
      max: 2000,
      inRange: {
        color: ['rgba(100, 200, 255, 0.2)', 'rgba(180, 250, 255, 0.85)']
      }
    },
    geo: {
      map: 'china',
      roam: true,
      zoom: 1.2,
      center: [105, 36],
      itemStyle: {
        areaColor: 'rgba(80, 200, 255, 0.15)',
        borderColor: 'rgba(100, 200, 255, 0.3)',
        borderWidth: 0.5
      },
      emphasis: {
        itemStyle: {
          areaColor: 'rgba(180, 250, 255, 0.5)',
          borderColor: '#00d4ff',
          borderWidth: 2
        },
        label: {
          show: true,
          color: '#fff'
        }
      }
    },
    series: [
      {
        name: '医疗资源指数',
        type: 'map',
        map: 'china',
        geoIndex: 0,
        data: mapData,
        itemStyle: {
          areaColor: (params) => {
            const v = params.value
            if (v >= 1000) return 'rgba(180, 250, 255, 0.85)'
            if (v >= 500) return 'rgba(160, 240, 255, 0.6)'
            if (v >= 200) return 'rgba(140, 230, 255, 0.4)'
            return 'rgba(100, 200, 255, 0.2)'
          }
        },
        emphasis: {
          itemStyle: {
            areaColor: 'rgba(0, 212, 255, 0.5)',
            borderColor: '#00d4ff',
            borderWidth: 2
          },
          label: {
            show: true,
            color: '#fff',
            fontWeight: 'bold'
          }
        }
      },
      {
        name: '三级甲等医院',
        type: 'scatter',
        coordinateSystem: 'geo',
        data: hospitalMarkers.map(p => ({
          name: p.name,
          value: [...p.coords, p.beds],
          level: p.level,
          beds: p.beds
        })),
        symbolSize: 18,
        itemStyle: {
          color: '#F56C6C',
          borderColor: '#fff',
          borderWidth: 2,
          shadowBlur: 15,
          shadowColor: 'rgba(245, 108, 108, 0.6)'
        },
        emphasis: {
          scale: 1.5,
          itemStyle: {
            shadowBlur: 25,
            shadowColor: '#F56C6C'
          }
        },
        zlevel: 2
      }
    ]
  }

  chart.setOption(option)

  chart.on('click', (params) => {
    if (params.name) {
      selectedProvince.value = { name: params.name }
      sidebarCollapsed.value = false
    }
  })

  chart.getZr().on('click', () => {
    selectedProvince.value = null
  })

  window.addEventListener('resize', () => chart.resize())
}

const initTrendChart = () => {
  const chart = echarts.init(trendChart.value)
  
  const option = {
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    legend: {
      data: ['床位数', '医师数'],
      textStyle: { color: 'rgba(255,255,255,0.7)' },
      top: 0
    },
    grid: { top: 40, bottom: 30, left: 50, right: 20 },
    xAxis: {
      type: 'category',
      data: ['2019', '2020', '2021', '2022', '2023'],
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)' }
    },
    yAxis: {
      type: 'value',
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)' },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [
      {
        name: '床位数',
        type: 'line',
        data: [880, 895, 912, 928, 945],
        smooth: true,
        lineStyle: { color: '#00d4ff', width: 2 },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(0, 212, 255, 0.3)' },
            { offset: 1, color: 'rgba(0, 212, 255, 0)' }
          ])
        },
        itemStyle: { color: '#00d4ff' }
      },
      {
        name: '医师数',
        type: 'line',
        data: [386, 398, 410, 419, 428],
        smooth: true,
        lineStyle: { color: '#00ff88', width: 2 },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(0, 255, 136, 0.3)' },
            { offset: 1, color: 'rgba(0, 255, 136, 0)' }
          ])
        },
        itemStyle: { color: '#00ff88' }
      }
    ]
  }
  
  chart.setOption(option)
}

const initRankingChart = () => {
  const chart = echarts.init(rankingChart.value)
  
  const data = [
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
  
  const option = {
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    grid: { top: 20, bottom: 20, left: 80, right: 30 },
    xAxis: {
      type: 'value',
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)' },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    yAxis: {
      type: 'category',
      data: data.map(d => d.name).reverse(),
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.8)' }
    },
    series: [{
      type: 'bar',
      data: data.map(d => ({
        value: d.value,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
            { offset: 0, color: '#00d4ff' },
            { offset: 1, color: '#0077ff' }
          ])
        }
      })).reverse(),
      barWidth: '60%',
      label: {
        show: true,
        position: 'right',
        color: '#fff',
        formatter: '{c}'
      }
    }]
  }
  
  chart.setOption(option)
}

const initDistributionChart = () => {
  const chart = echarts.init(distributionChart.value)
  
  const option = {
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    legend: {
      orient: 'vertical',
      right: 10,
      top: 'center',
      textStyle: { color: 'rgba(255,255,255,0.7)' }
    },
    series: [{
      type: 'pie',
      radius: ['50%', '70%'],
      center: ['40%', '50%'],
      avoidLabelOverlap: false,
      label: {
        show: false
      },
      emphasis: {
        label: {
          show: true,
          fontSize: 16,
          fontWeight: 'bold',
          color: '#fff'
        }
      },
      labelLine: { show: false },
      data: [
        { 
          value: 35, 
          name: '三级医院',
          itemStyle: { color: '#00d4ff' }
        },
        { 
          value: 45, 
          name: '二级医院',
          itemStyle: { color: '#00ff88' }
        },
        { 
          value: 20, 
          name: '一级及以下',
          itemStyle: { color: '#ffcc00' }
        }
      ]
    }]
  }
  
  chart.setOption(option)
}
</script>

<style scoped>
@import '@/styles/tech-theme.css';

.dashboard-container {
  padding: 20px;
  min-height: calc(100vh - 170px);
}

/* 筛选栏 */
.filter-bar {
  display: flex;
  gap: 20px;
  margin-bottom: 20px;
  padding: 15px 20px;
  background: var(--tech-bg-card);
  border: var(--tech-border);
  border-radius: 8px;
}

.filter-item {
  display: flex;
  align-items: center;
  gap: 10px;
}

.filter-label {
  color: var(--tech-cyan);
  font-size: 14px;
}

/* 统计卡片行 */
.stats-row {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 20px;
  margin-bottom: 20px;
}

.stat-card {
  display: flex;
  align-items: center;
  padding: 20px;
  position: relative;
}

.stat-icon {
  width: 60px;
  height: 60px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 15px;
  box-shadow: 0 0 20px rgba(0, 0, 0, 0.3);
}

.stat-icon .el-icon {
  font-size: 28px;
  color: white;
}

.stat-content {
  flex: 1;
}

.stat-label {
  font-size: 14px;
  color: var(--tech-text-muted);
  margin-bottom: 5px;
}

.stat-value {
  font-size: 28px;
  font-weight: bold;
  margin-bottom: 5px;
}

.stat-value .unit {
  font-size: 14px;
  margin-left: 5px;
  color: var(--tech-text-muted);
}

.stat-trend {
  font-size: 12px;
}

.stat-trend .up {
  color: var(--tech-green);
}

.stat-trend .down {
  color: var(--tech-red);
}

.stat-trend .trend-label {
  color: var(--tech-text-muted);
  margin-left: 5px;
}

/* 地图区域 */
.map-section {
  margin-bottom: 20px;
}

.map-container-wrapper {
  display: flex;
  height: 600px;
  background: var(--tech-bg-card);
  border: var(--tech-border);
  border-radius: 8px;
  overflow: hidden;
  position: relative;
}

.china-map {
  flex: 1;
  height: 100%;
}

/* 侧边栏 */
.sidebar {
  width: 320px;
  background: rgba(10, 22, 40, 0.95);
  border-left: 1px solid rgba(0, 212, 255, 0.3);
  transition: width 0.3s ease;
  position: relative;
  overflow: hidden;
}

.sidebar.collapsed {
  width: 50px;
}

.sidebar-toggle {
  position: absolute;
  left: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 24px;
  height: 60px;
  background: rgba(0, 212, 255, 0.2);
  border: 1px solid rgba(0, 212, 255, 0.3);
  border-radius: 0 4px 4px 0;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  z-index: 10;
  color: var(--tech-cyan);
  transition: all 0.3s ease;
}

.sidebar-toggle:hover {
  background: rgba(0, 212, 255, 0.4);
}

.sidebar-content {
  padding: 20px;
  padding-left: 30px;
  height: 100%;
  overflow-y: auto;
}

.sidebar-header {
  margin-bottom: 20px;
  padding-bottom: 15px;
  border-bottom: 1px solid rgba(0, 212, 255, 0.3);
}

.sidebar-header h3 {
  color: var(--tech-cyan);
  font-size: 18px;
  margin: 0;
}

.sidebar-collapsed-title {
  writing-mode: vertical-rl;
  text-orientation: mixed;
  padding: 20px 10px;
  color: var(--tech-cyan);
  font-size: 14px;
  letter-spacing: 4px;
}

/* 省份数据卡片 */
.province-data {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.data-card {
  display: flex;
  align-items: center;
  padding: 15px;
  background: rgba(0, 0, 0, 0.3);
  border: 1px solid rgba(0, 212, 255, 0.2);
  border-radius: 8px;
  transition: all 0.3s ease;
}

.data-card:hover {
  border-color: rgba(0, 212, 255, 0.5);
  box-shadow: 0 0 15px rgba(0, 212, 255, 0.2);
}

.data-icon {
  width: 45px;
  height: 45px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  margin-right: 12px;
}

.data-icon .el-icon {
  font-size: 22px;
  color: white;
}

.data-info {
  flex: 1;
}

.data-label {
  font-size: 13px;
  color: var(--tech-text-muted);
  margin-bottom: 4px;
}

.data-value {
  font-size: 22px;
  font-weight: bold;
}

.data-value .unit {
  font-size: 12px;
  margin-left: 3px;
  color: var(--tech-text-muted);
}

.no-selection {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 300px;
  color: var(--tech-text-muted);
}

.no-selection .el-icon {
  margin-bottom: 15px;
  color: rgba(0, 212, 255, 0.3);
}

/* 图表行 */
.charts-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
  margin-bottom: 20px;
}

.chart-panel {
  padding: 20px;
  position: relative;
}

.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
}

.chart-content {
  height: 280px;
}

/* 底部区域 */
.bottom-row {
  display: grid;
  grid-template-columns: 1fr 1fr 1fr;
  gap: 20px;
}

.info-panel {
  padding: 20px;
  position: relative;
}

/* 公平性指标 */
.metrics-list {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.metric-item {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.metric-info {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.metric-name {
  font-size: 14px;
  color: var(--tech-text-secondary);
}

.metric-value {
  font-size: 18px;
  font-weight: bold;
  font-family: 'DIN Alternate', sans-serif;
}

.metric-value.good {
  color: var(--tech-green);
}

.metric-value.normal {
  color: var(--tech-cyan);
}

.metric-value.warning {
  color: var(--tech-yellow);
}

.metric-bar {
  position: relative;
  height: 6px;
  border-radius: 3px;
  overflow: hidden;
}

.bar-bg {
  position: absolute;
  width: 100%;
  height: 100%;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 3px;
}

.bar-fill {
  position: absolute;
  height: 100%;
  border-radius: 3px;
  transition: width 0.5s ease;
  box-shadow: 0 0 10px currentColor;
}

/* 告警面板 */
.alerts-panel {
  display: flex;
  flex-direction: column;
}

.alert-badge {
  background: var(--tech-red);
  color: white;
  font-size: 12px;
  padding: 2px 8px;
  border-radius: 10px;
  margin-left: 10px;
}

.alerts-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
  overflow-y: auto;
  max-height: 280px;
}

.alert-item {
  display: flex;
  gap: 12px;
  padding: 12px;
  background: rgba(0, 0, 0, 0.2);
  border-radius: 6px;
  border-left: 3px solid transparent;
  transition: all 0.3s ease;
}

.alert-item:hover {
  background: rgba(0, 0, 0, 0.3);
}

.alert-item.success {
  border-left-color: var(--tech-green);
}

.alert-item.warning {
  border-left-color: var(--tech-yellow);
}

.alert-item.danger {
  border-left-color: var(--tech-red);
}

.alert-icon {
  padding-top: 2px;
}

.alert-content {
  flex: 1;
}

.alert-title {
  font-size: 14px;
  font-weight: 500;
  color: var(--tech-text-primary);
  margin-bottom: 4px;
}

.alert-desc {
  font-size: 12px;
  color: var(--tech-text-muted);
  margin-bottom: 4px;
}

.alert-time {
  font-size: 11px;
  color: var(--tech-text-muted);
}
</style>