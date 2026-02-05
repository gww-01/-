<template>
  <div class="map-container">
    <h1 class="page-title">医疗制图</h1>
    
    <el-row :gutter="20">
      <el-col :span="18">
        <el-card class="map-card">
          <template #header>
            <div class="map-header">
              <span>地图可视化</span>
              <el-radio-group v-model="mapType" size="small">
                <el-radio-button label="institutions">医疗机构</el-radio-button>
                <el-radio-button label="heatmap">可及性热力图</el-radio-button>
                <el-radio-button label="desert">医疗荒漠</el-radio-button>
              </el-radio-group>
            </div>
          </template>
          
          <div id="map" class="map-view"></div>
        </el-card>
      </el-col>
      
      <el-col :span="6">
        <el-card class="control-card">
          <template #header>
            <span>图层控制</span>
          </template>
          
          <div class="control-section">
            <h4>底图选择</h4>
            <el-radio-group v-model="baseMap" size="small" @change="changeBaseMap">
              <el-radio-button label="normal">标准</el-radio-button>
              <el-radio-button label="satellite">卫星</el-radio-button>
            </el-radio-group>
          </div>
          
          <div class="control-section">
            <h4>显示图层</h4>
            <el-checkbox v-model="layers.institutions" @change="toggleLayer">医疗机构</el-checkbox>
            <el-checkbox v-model="layers.heatmap" @change="toggleLayer">可及性热力</el-checkbox>
            <el-checkbox v-model="layers.isochrone" @change="toggleLayer">等时圈</el-checkbox>
            <el-checkbox v-model="layers.desert" @change="toggleLayer">医疗荒漠</el-checkbox>
          </div>
          
          <div class="control-section">
            <h4>等时圈设置</h4>
            <el-slider v-model="isochroneTime" :max="60" :step="5" show-stops />
            <div class="slider-label">{{ isochroneTime }} 分钟</div>
          </div>
          
          <div class="control-section">
            <h4>图例</h4>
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
        </el-card>
        
        <el-card class="info-card">
          <template #header>
            <span>统计信息</span>
          </template>
          
          <div class="stat-item">
            <div class="stat-label">显示机构数</div>
            <div class="stat-value">{{ displayStats.count }}</div>
          </div>
          
          <div class="stat-item">
            <div class="stat-label">总床位数</div>
            <div class="stat-value">{{ displayStats.beds.toLocaleString() }}</div>
          </div>
          
          <div class="stat-item">
            <div class="stat-label">总医师数</div>
            <div class="stat-value">{{ displayStats.doctors.toLocaleString() }}</div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted, reactive } from 'vue'
import L from 'leaflet'
import { mapApi } from '@/api'

let map = null
let markersLayer = null
let heatmapLayer = null
let desertLayer = null
let isochroneLayer = null

const mapType = ref('institutions')
const baseMap = ref('normal')
const isochroneTime = ref(30)

const layers = reactive({
  institutions: true,
  heatmap: false,
  isochrone: false,
  desert: false
})

const displayStats = reactive({
  count: 0,
  beds: 0,
  doctors: 0
})

const initMap = () => {
  map = L.map('map').setView([35.8617, 104.1954], 4)
  
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '© OpenStreetMap contributors'
  }).addTo(map)
  
  markersLayer = L.layerGroup().addTo(map)
  heatmapLayer = L.layerGroup().addTo(map)
  desertLayer = L.layerGroup().addTo(map)
  isochroneLayer = L.layerGroup().addTo(map)
  
  loadInstitutions()
}

const loadInstitutions = async () => {
  try {
    const res = await mapApi.getInstitutions({ year: 2023 })
    const data = res.data
    
    markersLayer.clearLayers()
    
    let totalBeds = 0
    let totalDoctors = 0
    
    data.features.forEach(feature => {
      const { coordinates } = feature.geometry
      const props = feature.properties
      
      const color = getLevelColor(props.level)
      
      const marker = L.circleMarker([coordinates[1], coordinates[0]], {
        radius: 6,
        fillColor: color,
        color: '#fff',
        weight: 1,
        opacity: 1,
        fillOpacity: 0.8
      }).bindPopup(`
        <b>${props.name}</b><br>
        等级: ${props.level || '未知'}<br>
        类型: ${props.type || '未知'}<br>
        床位数: ${props.beds || 0}<br>
        医师数: ${props.doctors || 0}
      `)
      
      markersLayer.addLayer(marker)
      
      totalBeds += props.beds || 0
      totalDoctors += props.doctors || 0
    })
    
    displayStats.count = data.features.length
    displayStats.beds = totalBeds
    displayStats.doctors = totalDoctors
  } catch (error) {
    console.error('加载医疗机构数据失败:', error)
  }
}

const loadHeatmap = async () => {
  try {
    const res = await mapApi.getHeatmap({ year: 2023 })
    const data = res.data
    
    heatmapLayer.clearLayers()
    
    data.features.forEach(feature => {
      const { coordinates } = feature.geometry
      const props = feature.properties
      
      const color = getAccessColor(props.access_index)
      const radius = props.nearest_time ? Math.min(props.nearest_time * 500, 20000) : 10000
      
      const circle = L.circle([coordinates[1], coordinates[0]], {
        radius: radius,
        fillColor: color,
        color: color,
        weight: 1,
        opacity: 0.5,
        fillOpacity: 0.3
      }).bindPopup(`
        <b>${props.region_name}</b><br>
        可及性指数: ${props.access_index?.toFixed(4) || 'N/A'}<br>
        最近时间: ${props.nearest_time?.toFixed(2) || 'N/A'} 分钟<br>
        医疗荒漠: ${props.is_medical_desert ? '是' : '否'}
      `)
      
      heatmapLayer.addLayer(circle)
    })
  } catch (error) {
    console.error('加载热力图数据失败:', error)
  }
}

const loadMedicalDeserts = async () => {
  try {
    const res = await mapApi.getMedicalDeserts({ year: 2023 })
    const data = res.data
    
    desertLayer.clearLayers()
    
    data.features.forEach(feature => {
      const { coordinates } = feature.geometry
      const props = feature.properties
      
      const marker = L.circleMarker([coordinates[1], coordinates[0]], {
        radius: 8,
        fillColor: '#000',
        color: '#F56C6C',
        weight: 2,
        opacity: 1,
        fillOpacity: 0.8
      }).bindPopup(`
        <b>${props.region_name}</b><br>
        可及性指数: ${props.access_index?.toFixed(4) || 'N/A'}<br>
        最近时间: ${props.nearest_time?.toFixed(2) || 'N/A'} 分钟<br>
        <span style="color: red;">⚠ 医疗荒漠区域</span>
      `)
      
      desertLayer.addLayer(marker)
    })
  } catch (error) {
    console.error('加载医疗荒漠数据失败:', error)
  }
}

const getLevelColor = (level) => {
  if (!level) return '#909399'
  if (level.includes('三级甲等')) return '#F56C6C'
  if (level.includes('三级')) return '#E6A23C'
  if (level.includes('二级')) return '#67C23A'
  return '#409EFF'
}

const getAccessColor = (index) => {
  if (!index || index < 0.3) return '#F56C6C'
  if (index < 0.6) return '#E6A23C'
  if (index < 0.8) return '#67C23A'
  return '#409EFF'
}

const changeBaseMap = () => {
  console.log('切换底图:', baseMap.value)
}

const toggleLayer = () => {
  if (layers.institutions) {
    map.addLayer(markersLayer)
  } else {
    map.removeLayer(markersLayer)
  }
  
  if (layers.heatmap) {
    loadHeatmap()
    map.addLayer(heatmapLayer)
  } else {
    map.removeLayer(heatmapLayer)
  }
  
  if (layers.desert) {
    loadMedicalDeserts()
    map.addLayer(desertLayer)
  } else {
    map.removeLayer(desertLayer)
  }
}

onMounted(() => {
  initMap()
})
</script>

<style scoped>
.map-container {
  padding: 20px;
}

.page-title {
  margin-bottom: 20px;
  font-size: 24px;
  color: #303133;
}

.map-card {
  height: calc(100vh - 140px);
}

.map-view {
  height: calc(100vh - 200px);
  border-radius: 4px;
}

.map-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.control-card {
  margin-bottom: 20px;
}

.control-section {
  margin-bottom: 20px;
}

.control-section h4 {
  margin-bottom: 10px;
  color: #606266;
  font-size: 14px;
}

.legend-item {
  display: flex;
  align-items: center;
  margin-bottom: 8px;
}

.legend-color {
  width: 16px;
  height: 16px;
  border-radius: 50%;
  margin-right: 8px;
}

.slider-label {
  text-align: center;
  margin-top: 5px;
  color: #909399;
}

.stat-item {
  margin-bottom: 15px;
  padding-bottom: 15px;
  border-bottom: 1px solid #EBEEF5;
}

.stat-item:last-child {
  border-bottom: none;
  margin-bottom: 0;
  padding-bottom: 0;
}

.stat-label {
  color: #909399;
  font-size: 14px;
  margin-bottom: 5px;
}

.stat-value {
  font-size: 20px;
  font-weight: bold;
  color: #303133;
}
</style>
