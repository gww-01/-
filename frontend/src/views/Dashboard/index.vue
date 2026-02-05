<template>
  <div class="dashboard-container">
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

    <!-- 底部区域 -->
    <div class="bottom-row">
      <!-- 公平性指标 -->
      <div class="info-panel tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="panel-header">
          <div class="tech-title">公平性指标</div>
        </div>
        
        <div class="metrics-list">
          <div class="metric-item" v-for="(metric, index) in equityMetrics" :key="index">
            <div class="metric-info">
              <span class="metric-name">{{ metric.name }}</span>
              <span class="metric-value" :class="metric.status">{{ metric.value }}</span>
            </div>
            <div class="metric-bar">
              <div class="bar-bg"></div>
              <div class="bar-fill" :style="{ width: metric.percent + '%', background: metric.color }"></div>
            </div>
          </div>
        </div>
      </div>

      <!-- 资源分布 -->
      <div class="info-panel tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="panel-header">
          <div class="tech-title">资源分布概览</div>
        </div>
        
        <div ref="distributionChart" class="chart-content"></div>
      </div>

      <!-- 实时告警 -->
      <div class="info-panel tech-card alerts-panel">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="panel-header">
          <div class="tech-title">实时监测</div>
          <div class="alert-badge">{{ alerts.length }}</div>
        </div>
        
        <div class="alerts-list">
          <div class="alert-item" v-for="(alert, index) in alerts" :key="index" :class="alert.level">
            <div class="alert-icon">
              <span class="tech-status" :class="alert.level"></span>
            </div>
            <div class="alert-content">
              <div class="alert-title">{{ alert.title }}</div>
              <div class="alert-desc">{{ alert.desc }}</div>
              <div class="alert-time">{{ alert.time }}</div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import * as echarts from 'echarts'
import { 
  OfficeBuilding, FirstAidKit, User, Warning,
  TrendCharts, Location, DataLine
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

// 公平性指标
const equityMetrics = ref([
  { name: '基尼系数', value: '0.285', percent: 28.5, color: '#00ff88', status: 'good' },
  { name: '每千人口床位', value: '6.8', percent: 68, color: '#00d4ff', status: 'normal' },
  { name: '每千人口医师', value: '3.2', percent: 64, color: '#00d4ff', status: 'normal' },
  { name: '泰尔指数', value: '0.126', percent: 12.6, color: '#ffcc00', status: 'warning' }
])

// 告警数据
const alerts = ref([
  { level: 'danger', title: '医疗荒漠预警', desc: '西部地区3个县医疗资源严重不足', time: '10分钟前' },
  { level: 'warning', title: '资源分布不均', desc: '东部地区基尼系数超过警戒线', time: '30分钟前' },
  { level: 'success', title: '资源增长达标', desc: '本年度床位增长达到预期目标', time: '1小时前' },
  { level: 'warning', title: '医师缺口预警', desc: '农村地区医师缺口约5000人', time: '2小时前' }
])

const trendChart = ref(null)
const rankingChart = ref(null)
const distributionChart = ref(null)

onMounted(() => {
  initTrendChart()
  initRankingChart()
  initDistributionChart()
})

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
