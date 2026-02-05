<template>
  <div class="prediction-container">
    <h1 class="page-title">预测演化</h1>
    
    <el-row :gutter="20">
      <el-col :span="12">
        <el-card>
          <template #header>
            <div class="card-header">
              <span>医疗资源需求预测</span>
              <el-radio-group v-model="predictionType" size="small">
                <el-radio-button label="resource">资源需求</el-radio-button>
                <el-radio-button label="accessibility">可及性</el-radio-button>
              </el-radio-group>
            </div>
          </template>
          
          <div ref="predictionChart" class="chart-container"></div>
        </el-card>
      </el-col>
      
      <el-col :span="12">
        <el-card>
          <template #header>
            <span>供需缺口预测</span>
          </template>
          
          <div ref="gapChart" class="chart-container"></div>
        </el-card>
      </el-col>
    </el-row>
    
    <el-row :gutter="20" class="second-row">
      <el-col :span="24">
        <el-card>
          <template #header>
            <span>情景模拟参数设置</span>
          </template>
          
          <el-form :model="scenarioForm" label-width="150px">
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="人口增长率(%)">
                  <el-slider v-model="scenarioForm.populationGrowth" :max="5" :step="0.1" show-input />
                </el-form-item>
              </el-col>
              
              <el-col :span="8">
                <el-form-item label="城镇化率(%)">
                  <el-slider v-model="scenarioForm.urbanization" :max="100" :step="1" show-input />
                </el-form-item>
              </el-col>
              
              <el-col :span="8">
                <el-form-item label="老龄化率(%)">
                  <el-slider v-model="scenarioForm.aging" :max="50" :step="0.5" show-input />
                </el-form-item>
              </el-col>
            </el-row>
            
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="新建医院数量">
                  <el-input-number v-model="scenarioForm.newHospitals" :min="0" :max="1000" />
                </el-form-item>
              </el-col>
              
              <el-col :span="8">
                <el-form-item label="新增床位数">
                  <el-input-number v-model="scenarioForm.newBeds" :min="0" :max="100000" :step="1000" />
                </el-form-item>
              </el-col>
              
              <el-col :span="8">
                <el-form-item label="新增医师数">
                  <el-input-number v-model="scenarioForm.newDoctors" :min="0" :max="50000" :step="1000" />
                </el-form-item>
              </el-col>
            </el-row>
            
            <el-form-item>
              <el-button type="primary" @click="runSimulation">运行情景模拟</el-button>
              <el-button @click="resetScenario">重置参数</el-button>
            </el-form-item>
          </el-form>
        </el-card>
      </el-col>
    </el-row>
    
    <el-row :gutter="20" class="third-row" v-if="simulationResult">
      <el-col :span="24">
        <el-card>
          <template #header>
            <span>情景模拟结果</span>
          </template>
          
          <el-row :gutter="20">
            <el-col :span="6">
              <div class="result-item">
                <div class="result-label">预测年份</div>
                <div class="result-value">{{ simulationResult.targetYear }}</div>
              </div>
            </el-col>
            
            <el-col :span="6">
              <div class="result-item">
                <div class="result-label">预计床位数</div>
                <div class="result-value">{{ simulationResult.predictedBeds.toLocaleString() }}</div>
              </div>
            </el-col>
            
            <el-col :span="6">
              <div class="result-item">
                <div class="result-label">供需缺口</div>
                <div class="result-value" :class="{ 'negative': simulationResult.gap < 0 }">
                  {{ simulationResult.gap > 0 ? '+' : '' }}{{ simulationResult.gap.toLocaleString() }}
                </div>
              </div>
            </el-col>
            
            <el-col :span="6">
              <div class="result-item">
                <div class="result-label">基尼系数变化</div>
                <div class="result-value" :class="{ 'improved': simulationResult.giniChange < 0 }">
                  {{ simulationResult.giniChange > 0 ? '+' : '' }}{{ simulationResult.giniChange.toFixed(3) }}
                </div>
              </div>
            </el-col>
          </el-row>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, onMounted, reactive } from 'vue'
import * as echarts from 'echarts'
import { predictionApi } from '@/api'

const predictionType = ref('resource')
const predictionChart = ref(null)
const gapChart = ref(null)

const scenarioForm = reactive({
  populationGrowth: 0.5,
  urbanization: 65,
  aging: 18,
  newHospitals: 100,
  newBeds: 50000,
  newDoctors: 20000
})

const simulationResult = ref(null)

const initPredictionChart = async () => {
  try {
    const res = await predictionApi.getResource({ prediction_type: predictionType.value })
    const data = res.data
    
    const years = [...new Set(data.map(d => d.target_year))].sort()
    const regions = [...new Set(data.map(d => d.region_name))].slice(0, 3)
    
    const series = regions.map(region => {
      const regionData = data.filter(d => d.region_name === region)
      return {
        name: region,
        type: 'line',
        data: years.map(year => {
          const item = regionData.find(d => d.target_year === year)
          return item ? item.predicted_value : 0
        }),
        smooth: true
      }
    })
    
    // 添加置信区间
    series.push({
      name: '置信区间上限',
      type: 'line',
      lineStyle: { opacity: 0 },
      areaStyle: { color: 'rgba(64, 158, 255, 0.1)' },
      stack: 'confidence',
      symbol: 'none',
      data: years.map(year => {
        const item = data.find(d => d.target_year === year)
        return item ? item.confidence_upper - item.predicted_value : 0
      })
    })
    
    series.push({
      name: '置信区间下限',
      type: 'line',
      lineStyle: { opacity: 0 },
      areaStyle: { color: 'rgba(64, 158, 255, 0.1)' },
      stack: 'confidence',
      symbol: 'none',
      data: years.map(year => {
        const item = data.find(d => d.target_year === year)
        return item ? item.predicted_value - item.confidence_lower : 0
      })
    })
    
    const chart = echarts.init(predictionChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis' },
      legend: { data: [...regions, '置信区间'], bottom: 0 },
      grid: { top: 30, bottom: 60 },
      xAxis: { type: 'category', data: years },
      yAxis: { type: 'value', name: '预测值' },
      series
    })
  } catch (error) {
    console.error('加载预测数据失败:', error)
  }
}

const initGapChart = async () => {
  try {
    const res = await predictionApi.getDemandGap({})
    const data = res.data
    
    const years = [...new Set(data.map(d => d.target_year))].sort()
    
    const chart = echarts.init(gapChart.value)
    chart.setOption({
      tooltip: { trigger: 'axis' },
      grid: { top: 30, bottom: 30 },
      xAxis: { type: 'category', data: years },
      yAxis: { type: 'value', name: '供需缺口' },
      series: [{
        type: 'bar',
        data: years.map(year => {
          const item = data.find(d => d.target_year === year)
          return {
            value: item ? item.predicted_gap : 0,
            itemStyle: {
              color: item && item.predicted_gap < 0 ? '#67C23A' : '#F56C6C'
            }
          }
        })
      }]
    })
  } catch (error) {
    console.error('加载缺口数据失败:', error)
  }
}

const runSimulation = () => {
  // 模拟计算结果
  const baseBeds = 800000
  const growthFactor = 1 + (scenarioForm.populationGrowth / 100)
  const demandIncrease = Math.pow(growthFactor, 5)
  
  const predictedBeds = baseBeds * demandIncrease + scenarioForm.newBeds
  const demand = baseBeds * demandIncrease * 1.1
  const gap = predictedBeds - demand
  
  simulationResult.value = {
    targetYear: 2028,
    predictedBeds: Math.round(predictedBeds),
    gap: Math.round(gap),
    giniChange: scenarioForm.newHospitals > 50 ? -0.025 : 0.01
  }
}

const resetScenario = () => {
  scenarioForm.populationGrowth = 0.5
  scenarioForm.urbanization = 65
  scenarioForm.aging = 18
  scenarioForm.newHospitals = 100
  scenarioForm.newBeds = 50000
  scenarioForm.newDoctors = 20000
  simulationResult.value = null
}

onMounted(() => {
  initPredictionChart()
  initGapChart()
})
</script>

<style scoped>
.prediction-container {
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
  height: 300px;
}

.second-row {
  margin-top: 20px;
}

.third-row {
  margin-top: 20px;
}

.result-item {
  text-align: center;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 8px;
}

.result-label {
  font-size: 14px;
  color: #909399;
  margin-bottom: 10px;
}

.result-value {
  font-size: 28px;
  font-weight: bold;
  color: #303133;
}

.result-value.negative {
  color: #F56C6C;
}

.result-value.improved {
  color: #67C23A;
}
</style>
