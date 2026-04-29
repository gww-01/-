<!-- src/views/DistributionView.vue -->
<template>
  <div class="distribution-view">
    <FilterPanel />
    
    <div class="main-content">
      <!-- 上：地图 -->
      <div class="map-section">
        <MapViewer />
      </div>
      
      <!-- 下：图表区 -->
      <div class="charts-section">
        <el-row :gutter="16">
          <el-col :span="12">
            <ChartBox title="时序演变趋势">
              <v-chart class="chart" :option="timeSeriesOption" autoresize />
            </ChartBox>
          </el-col>
          <el-col :span="12">
            <ChartBox title="东中西部对比">
              <v-chart class="chart" :option="regionCompareOption" autoresize />
            </ChartBox>
          </el-col>
        </el-row>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue';
import { use } from 'echarts/core';
import { CanvasRenderer } from 'echarts/renderers';
import { LineChart, BarChart } from 'echarts/charts';
import { GridComponent, TooltipComponent, LegendComponent, TitleComponent } from 'echarts/components';
import VChart from 'vue-echarts';
import { useAnalysisStore } from '@/stores/analysisStore.js';
import FilterPanel from '@/components/FilterPanel.vue';
import MapViewer from '@/components/MapViewer.vue';
import ChartBox from '@/components/ChartBox.vue';
import { getTimeSeries } from '@/data/medicalData.js';

use([CanvasRenderer, LineChart, BarChart, GridComponent, TooltipComponent, LegendComponent, TitleComponent]);

const store = useAnalysisStore();

// 时序图：展示当前筛选区域下，各指标10年变化
const timeSeriesOption = computed(() => {
  const provinces = store.regionFilter === 'all' 
    ? ['北京', '上海', '广东', '四川', '甘肃'] // 代表性省份
    : store.filteredData.map(d => d.province).slice(0, 6);
  
  const series = provinces.map((prov, idx) => {
    const data = getTimeSeries(prov, store.currentIndicator);
    return {
      name: prov,
      type: 'line',
      smooth: true,
      symbol: 'circle',
      symbolSize: 6,
      data: data.map(d => d.value),
      lineStyle: { width: 3 },
    };
  });

  return {
    tooltip: { trigger: 'axis' },
    legend: { data: provinces, bottom: 0, textStyle: { fontSize: 11 } },
    grid: { left: '3%', right: '4%', bottom: '15%', top: '10%', containLabel: true },
    xAxis: { 
      type: 'category', 
      data: store.years,
      axisLabel: { fontSize: 11 }
    },
    yAxis: { 
      type: 'value', 
      name: store.currentIndicatorInfo.unit,
      nameTextStyle: { fontSize: 11 }
    },
    series,
  };
});

// 柱状图：东中西部均值对比（带全国均值参考线）
const regionCompareOption = computed(() => {
  const stats = store.regionStats;
  const data = stats.map(s => s.mean);
  const names = stats.map(s => s.region);
  
  const markLine = store.compareMode ? {
    data: [{ yAxis: store.nationalMean, name: '全国均值' }],
    lineStyle: { color: '#f56c6c', type: 'dashed' },
    label: { formatter: '全国均值: {c}' }
  } : null;

  return {
    tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
    grid: { left: '3%', right: '4%', bottom: '3%', top: '10%', containLabel: true },
    xAxis: { type: 'category', data: names },
    yAxis: { type: 'value', name: store.currentIndicatorInfo.unit },
    series: [{
      type: 'bar',
      data,
      itemStyle: {
        color: (params) => ['#409eff', '#67c23a', '#e6a23c'][params.dataIndex] || '#409eff'
      },
      barWidth: '40%',
      markLine: markLine || undefined
    }]
  };
});
</script>

<style scoped>
.distribution-view {
  display: flex;
  height: calc(100vh - 60px); /* 减去顶部导航 */
}
.main-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
.map-section {
  flex: 1.5;
  min-height: 0;
  padding: 12px;
  background: #f5f7fa;
}
.charts-section {
  flex: 1;
  padding: 12px;
  background: #fff;
  border-top: 1px solid #e4e7ed;
  overflow-y: auto;
}
.chart {
  width: 100%;
  height: 280px;
}
</style>