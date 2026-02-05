<template>
  <div class="optimization-container">
    <h1 class="page-title">优化布局</h1>
    
    <el-row :gutter="20">
      <el-col :span="16">
        <el-card class="map-card">
          <template #header>
            <div class="card-header">
              <span>优化建议地图</span>
              <el-radio-group v-model="suggestionType" size="small">
                <el-radio-button label="">全部</el-radio-button>
                <el-radio-button label="new_facility">新建机构</el-radio-button>
                <el-radio-button label="upgrade">升级扩容</el-radio-button>
              </el-radio-group>
            </div>
          </template>
          
          <div id="optimizationMap" class="map-view"></div>
        </el-card>
      </el-col>
      
      <el-col :span="8">
        <el-card>
          <template #header>
            <span>优化建议列表</span>
          </template>
          
          <el-timeline>
            <el-timeline-item
              v-for="item in suggestions"
              :key="item.id"
              :type="getPriorityType(item.priority)"
              :timestamp="`优先级: ${item.priority}`"
            >
              <h4>{{ item.title }}</h4>
              <p>{{ item.description }}</p>
              <el-tag size="small" :type="getTypeTag(item.suggestion_type)">
                {{ getTypeLabel(item.suggestion_type) }}
              </el-tag>
              <el-tag size="small" style="margin-left: 5px;">
                预期改善: {{ item.expected_improvement }}%
              </el-tag>
            </el-timeline-item>
          </el-timeline>
        </el-card>
      </el-col>
    </el-row>
    
    <el-row :gutter="20" class="second-row">
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>What-if 情景分析</span>
          </template>
          
          <el-form :model="whatIfForm" label-width="140px">
            <el-form-item label="选择区域">
              <el-select v-model="whatIfForm.regionCode" placeholder="选择区域">
                <el-option label="北京市" value="110000" />
                <el-option label="上海市" value="310000" />
                <el-option label="广东省" value="440000" />
              </el-select>
            </el-form-item>
            
            <el-form-item label="新建医疗机构">
              <el-input-number v-model="whatIfForm.newFacilities" :min="0" :max="10" />
            </el-form-item>
            
            <el-form-item label="新增床位">
              <el-input-number v-model="whatIfForm.newBeds" :min="0" :max="10000" :step="100" />
            </el-form-item>
            
            <el-form-item label="道路改善">
              <el-switch v-model="whatIfForm.roadImprovement" />
            </el-form-item>
            
            <el-form-item>
              <el-button type="primary" @click="runWhatIf">模拟分析</el-button>
            </el-form-item>
          </el-form>
          
          <div v-if="whatIfResult" class="whatif-result">
            <el-divider />
            <h4>模拟结果</h4>
            
            <el-descriptions :column="2" border>
              <el-descriptions-item label="预期改善率">
                <span style="color: #67C23A; font-weight: bold;">
                  {{ whatIfResult.estimated_improvement }}%
                </span>
              </el-descriptions-item>
              <el-descriptions-item label="预估成本">
                {{ whatIfResult.estimated_cost.toLocaleString() }} 万元
              </el-descriptions-item>
              <el-descriptions-item label="受益人口">
                {{ whatIfResult.affected_population.toLocaleString() }} 人
              </el-descriptions-item>
            </el-descriptions>
          </div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>最优选址分析</span>
          </template>
          
          <el-table :data="optimalLocations" border stripe height="400">
            <el-table-column type="index" label="排名" width="60" align="center" />
            
            <el-table-column prop="region_name" label="建议区域" min-width="120" />
            
            <el-table-column prop="priority" label="优先级" width="80" align="center">
              <template #default="scope">
                <el-tag :type="getPriorityType(scope.row.priority)">
                  {{ scope.row.priority }}
                </el-tag>
              </template>
            </el-table-column>
            
            <el-table-column prop="expected_beds" label="建议床位数" width="100" align="right" />
            
            <el-table-column prop="expected_doctors" label="建议医师数" width="100" align="right" />
            
            <el-table-column prop="estimated_cost" label="预估成本(万元)" width="120" align="right">
              <template #default="scope">
                {{ scope.row.estimated_cost.toLocaleString() }}
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import L from 'leaflet'
import { optimizationApi } from '@/api'

let map = null
let markersLayer = null

const suggestionType = ref('')
const suggestions = ref([])
const optimalLocations = ref([])

const whatIfForm = ref({
  regionCode: '',
  newFacilities: 1,
  newBeds: 500,
  roadImprovement: false
})

const whatIfResult = ref(null)

const initMap = () => {
  map = L.map('optimizationMap').setView([35.8617, 104.1954], 4)
  
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '© OpenStreetMap contributors'
  }).addTo(map)
  
  markersLayer = L.layerGroup().addTo(map)
}

const loadSuggestions = async () => {
  try {
    const res = await optimizationApi.getSuggestions({
      suggestion_type: suggestionType.value,
      limit: 10
    })
    suggestions.value = res.data
    
    // 在地图上显示建议位置
    markersLayer.clearLayers()
    res.data.forEach(item => {
      if (item.lat && item.lng) {
        const color = getPriorityColor(item.priority)
        const marker = L.circleMarker([item.lat, item.lng], {
          radius: 8,
          fillColor: color,
          color: '#fff',
          weight: 2,
          opacity: 1,
          fillOpacity: 0.8
        }).bindPopup(`
          <b>${item.title}</b><br>
          ${item.description}<br>
          优先级: ${item.priority}<br>
          预期改善: ${item.expected_improvement}%
        `)
        
        markersLayer.addLayer(marker)
      }
    })
  } catch (error) {
    console.error('加载建议失败:', error)
  }
}

const loadOptimalLocations = async () => {
  try {
    const res = await optimizationApi.getOptimalLocations({ limit: 10 })
    optimalLocations.value = res.data.features.map(f => f.properties)
  } catch (error) {
    console.error('加载最优选址失败:', error)
  }
}

const runWhatIf = async () => {
  try {
    const res = await optimizationApi.getWhatIf({
      region_code: whatIfForm.value.regionCode,
      new_facilities: whatIfForm.value.newFacilities,
      new_beds: whatIfForm.value.newBeds,
      road_improvement: whatIfForm.value.roadImprovement
    })
    whatIfResult.value = res.data
  } catch (error) {
    console.error('What-if分析失败:', error)
  }
}

const getPriorityType = (priority) => {
  if (priority >= 8) return 'danger'
  if (priority >= 5) return 'warning'
  return 'info'
}

const getPriorityColor = (priority) => {
  if (priority >= 8) return '#F56C6C'
  if (priority >= 5) return '#E6A23C'
  return '#409EFF'
}

const getTypeTag = (type) => {
  const map = {
    'new_facility': 'success',
    'upgrade': 'warning',
    'resource_reallocation': 'info',
    'road_improvement': 'primary'
  }
  return map[type] || 'info'
}

const getTypeLabel = (type) => {
  const map = {
    'new_facility': '新建机构',
    'upgrade': '升级扩容',
    'resource_reallocation': '资源重配',
    'road_improvement': '道路改善'
  }
  return map[type] || type
}

onMounted(() => {
  initMap()
  loadSuggestions()
  loadOptimalLocations()
})
</script>

<style scoped>
.optimization-container {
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

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.second-row {
  margin-top: 20px;
}

.whatif-result {
  margin-top: 20px;
}

.whatif-result h4 {
  margin-bottom: 15px;
  color: #303133;
}

:deep(.el-timeline-item__content) {
  h4 {
    margin: 0 0 5px 0;
    font-size: 14px;
  }
  p {
    margin: 0 0 10px 0;
    font-size: 13px;
    color: #606266;
  }
}
</style>
