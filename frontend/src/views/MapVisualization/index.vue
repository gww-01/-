<template>
  <div class="map-container">
    <h1 class="page-title">医疗制图</h1>
    
    <!-- 筛选条件 -->
    <div class="filter-bar">
      <div class="filter-item">
        <span class="filter-label">年份</span>
        <el-select v-model="filterYear" size="small" class="tech-input">
          <el-option label="2023年" value="2023" />
          <el-option label="2022年" value="2022" />
          <el-option label="2021年" value="2021" />
        </el-select>
      </div>
      <div class="filter-item">
        <span class="filter-label">区域</span>
        <el-select v-model="filterRegion" size="small" class="tech-input" placeholder="选择省份">
          <el-option label="全国" value="" />
          <el-option v-for="province in allProvinces" :key="province" :label="province" :value="province" />
        </el-select>
      </div>
      <div class="filter-item">
        <span class="filter-label">图层</span>
        <el-radio-group v-model="mapType" size="small">
          <el-radio-button label="institutions">医疗机构</el-radio-button>
          <el-radio-button label="heatmap">可及性热力</el-radio-button>
          <el-radio-button label="desert">医疗荒漠</el-radio-button>
        </el-radio-group>
      </div>
    </div>
    
    <!-- 地图和图表区域 -->
    <div class="map-charts-wrapper">
      <!-- 左侧地图 -->
      <div class="map-main">
        <div id="map" class="map-view"></div>
        
        <!-- 图例 -->
        <div class="map-legend">
          <div class="legend-title">图例</div>
          <div class="legend-item">
            <span class="legend-color" style="background: #F56C6C;"></span>
            <span>三级甲等</span>
          </div>
          <div class="legend-item">
            <span class="legend-color" style="background: #E6A23C;"></span>
            <span>三级乙等</span>
          </div>
          <div class="legend-item">
            <span class="legend-color" style="background: #67C23A;"></span>
            <span>二级医院</span>
          </div>
          <div class="legend-item">
            <span class="legend-color" style="background: #409EFF;"></span>
            <span>一级及以下</span>
          </div>
          <div class="legend-item">
            <span class="legend-color" style="background: #000;"></span>
            <span>医疗荒漠</span>
          </div>
        </div>
      </div>
      
      <!-- 右侧图表 -->
      <div class="charts-sidebar">
        <div class="chart-box">
          <div class="chart-title">医疗机构等级分布</div>
          <div ref="levelChart" class="chart-content"></div>
        </div>
        
        <div class="chart-box">
          <div class="chart-title">区域医疗资源对比</div>
          <div ref="regionChart" class="chart-content"></div>
        </div>
        
        <div class="chart-box">
          <div class="chart-title">可及性指数分布</div>
          <div ref="accessChart" class="chart-content"></div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import L from 'leaflet'
import * as echarts from 'echarts'
import { mapApi } from '@/api'

let map = null
let chinaLayer = null
let selectedLayer = null

const mapType = ref('institutions')
const filterYear = ref('2023')
const filterRegion = ref('')

const levelChart = ref(null)
const regionChart = ref(null)
const accessChart = ref(null)

const allProvinces = [
  '北京市', '天津市', '上海市', '重庆市',
  '河北省', '山西省', '辽宁省', '吉林省', '黑龙江省',
  '江苏省', '浙江省', '安徽省', '福建省', '江西省', '山东省',
  '河南省', '湖北省', '湖南省', '广东省', '海南省',
  '四川省', '贵州省', '云南省', '陕西省', '甘肃省', '青海省',
  '内蒙古自治区', '广西壮族自治区', '西藏自治区',
  '宁夏回族自治区', '新疆维吾尔自治区'
]

const initMap = async () => {
  map = L.map('map', { minZoom: 3 }).setView([35.8617, 104.1954], 4)
  
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '© OpenStreetMap contributors'
  }).addTo(map)

  const chinaData = await fetch('/china.json').then(r => r.json())
  
  const provinceColors = {}
  chinaData.features.forEach(f => {
    provinceColors[f.properties.name] = 'rgba(5, 30, 60, 0.8)'
  })

  chinaLayer = L.geoJSON(chinaData, {
    style: feature => ({
      fillColor: provinceColors[feature.properties.name] || 'rgba(5, 30, 60, 0.8)',
      fillOpacity: 0.6,
      color: 'rgba(0, 212, 255, 0.4)',
      weight: 1
    }),
    onEachFeature: (feature, layer) => {
      layer.on({
        mouseover: e => {
          if (filterRegion.value !== feature.properties.name) {
            e.target.setStyle({ fillOpacity: 0.6, weight: 2 })
          }
        },
        mouseout: e => {
          if (filterRegion.value !== feature.properties.name) {
            chinaLayer.resetStyle(e.target)
          }
        },
        click: e => {
          filterRegion.value = feature.properties.name
        }
      })
    }
  }).addTo(map)

  loadInstitutions()
}

const highlightProvince = (provinceName) => {
  if (selectedLayer) {
    map.removeLayer(selectedLayer)
    selectedLayer = null
  }
  chinaLayer.eachLayer(layer => {
    if (layer.feature.properties.name === provinceName) {
      layer.setStyle({ fillColor: '#00d4ff', fillOpacity: 0.5, color: '#00d4ff', weight: 3 })
    } else {
      layer.setStyle({ fillOpacity: 0.1 })
    }
  })
  const feat = chinaLayer.getLayers().find(l => l.feature.properties.name === provinceName)
  if (feat) {
    map.fitBounds(feat.getBounds(), { padding: [50, 50] })
  }
}

watch(filterRegion, (newVal) => {
  if (newVal) {
    highlightProvince(newVal)
  } else {
    if (chinaLayer) {
      chinaLayer.eachLayer(layer => {
        layer.setStyle({ fillColor: 'rgba(0, 212, 255, 0.15)', fillOpacity: 0.3, weight: 1 })
      })
    }
    map.setView([35.8617, 104.1954], 4)
  }
})

const loadInstitutions = async () => {
  try {
    const res = await mapApi.getInstitutions({ year: filterYear.value })
    const data = res.data
    
    data.forEach(item => {
      const color = getLevelColor(item.level)
      
      L.circleMarker([item.lat, item.lng], {
        radius: 8,
        fillColor: color,
        color: '#fff',
        weight: 1,
        opacity: 1,
        fillOpacity: 0.8
      }).bindPopup(`
        <b>${item.name}</b><br>
        等级: ${item.level || '未知'}<br>
        床位数: ${item.beds || 0}
      `).addTo(map)
    })
  } catch (error) {
    console.error('加载医疗机构数据失败:', error)
  }
}

const getLevelColor = (level) => {
  if (!level) return '#909399'
  if (level.includes('三级甲等')) return '#F56C6C'
  if (level.includes('三级')) return '#E6A23C'
  if (level.includes('二级')) return '#67C23A'
  return '#409EFF'
}

const initLevelChart = () => {
  const chart = echarts.init(levelChart.value)
  
  chart.setOption({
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
      textStyle: { color: 'rgba(255,255,255,0.7)', fontSize: 11 }
    },
    series: [{
      type: 'pie',
      radius: ['40%', '70%'],
      center: ['40%', '50%'],
      data: [
        { value: 156, name: '三级甲等', itemStyle: { color: '#F56C6C' } },
        { value: 234, name: '三级乙等', itemStyle: { color: '#E6A23C' } },
        { value: 892, name: '二级医院', itemStyle: { color: '#67C23A' } },
        { value: 1568, name: '一级及以下', itemStyle: { color: '#409EFF' } }
      ],
      label: {
        show: false
      }
    }]
  })
}

const initRegionChart = () => {
  const chart = echarts.init(regionChart.value)
  
  const data = [
    { name: '北京市', value: 650 },
    { name: '上海市', value: 520 },
    { name: '广东省', value: 1680 },
    { name: '江苏省', value: 1420 },
    { name: '浙江省', value: 1080 },
    { name: '山东省', value: 1520 },
    { name: '四川省', value: 1280 },
    { name: '河南省', value: 1380 }
  ]
  
  chart.setOption({
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    grid: { top: 20, bottom: 20, left: 80, right: 20 },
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
      axisLabel: { color: 'rgba(255,255,255,0.8)', fontSize: 11 }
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
        fontSize: 11,
        formatter: '{c}'
      }
    }]
  })
}

const initAccessChart = () => {
  const chart = echarts.init(accessChart.value)
  
  chart.setOption({
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(10, 22, 40, 0.9)',
      borderColor: '#00d4ff',
      textStyle: { color: '#fff' }
    },
    grid: { top: 30, bottom: 30, left: 50, right: 20 },
    xAxis: {
      type: 'category',
      data: ['<0.3', '0.3-0.5', '0.5-0.7', '0.7-0.9', '>0.9'],
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)' }
    },
    yAxis: {
      type: 'value',
      axisLine: { lineStyle: { color: 'rgba(255,255,255,0.2)' } },
      axisLabel: { color: 'rgba(255,255,255,0.6)' },
      splitLine: { lineStyle: { color: 'rgba(255,255,255,0.1)' } }
    },
    series: [{
      type: 'bar',
      data: [
        { value: 156, itemStyle: { color: '#F56C6C' } },
        { value: 389, itemStyle: { color: '#E6A23C' } },
        { value: 678, itemStyle: { color: '#ffcc00' } },
        { value: 892, itemStyle: { color: '#67C23A' } },
        { value: 567, itemStyle: { color: '#00d4ff' } }
      ],
      barWidth: '50%'
    }]
  })
}

onMounted(() => {
  initMap()
  initLevelChart()
  initRegionChart()
  initAccessChart()
})
</script>

<style scoped>
.map-container {
  padding: 20px;
}

.page-title {
  margin-bottom: 20px;
  font-size: 24px;
  color: var(--tech-cyan);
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
  font-size: 12px;
}

/* 地图和图表布局 */
.map-charts-wrapper {
  display: flex;
  gap: 20px;
  height: calc(100vh - 240px);
}

.map-main {
  flex: 2;
  position: relative;
  background: var(--tech-bg-card);
  border: var(--tech-border);
  border-radius: 8px;
  overflow: hidden;
}

.map-view {
  width: 100%;
  height: 100%;
  background: rgba(5, 15, 30, 0.95);
}

.map-legend {
  position: absolute;
  bottom: 20px;
  left: 20px;
  background: rgba(10, 22, 40, 0.9);
  border: 1px solid rgba(0, 212, 255, 0.3);
  border-radius: 8px;
  padding: 15px;
  min-width: 150px;
}

.legend-title {
  color: var(--tech-cyan);
  font-weight: bold;
  margin-bottom: 10px;
  font-size: 14px;
}

.legend-item {
  display: flex;
  align-items: center;
  margin-bottom: 8px;
  color: rgba(255, 255, 255, 0.8);
  font-size: 12px;
}

.legend-color {
  width: 12px;
  height: 12px;
  border-radius: 50%;
  margin-right: 8px;
}

/* 右侧图表 */
.charts-sidebar {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 15px;
  min-width: 300px;
}

.chart-box {
  flex: 1;
  background: var(--tech-bg-card);
  border: var(--tech-border);
  border-radius: 8px;
  padding: 15px;
  display: flex;
  flex-direction: column;
}

.chart-title {
  color: var(--tech-cyan);
  font-size: 14px;
  font-weight: 500;
  margin-bottom: 10px;
  padding-left: 10px;
  border-left: 3px solid var(--tech-cyan);
}

.chart-content {
  flex: 1;
  min-height: 150px;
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