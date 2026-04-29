<!-- src/components/InsightCard.vue -->
<template>
  <el-card class="insight-card" shadow="hover">
    <template #header>
      <div class="card-header">
        <el-icon><Info-Filled /></el-icon>
        <span>数据洞察</span>
      </div>
    </template>
    <p class="insight-text">{{ store.insight }}</p>
    
    <div class="metrics" v-if="store.currentIndicatorInfo.type === 'fairness'">
      <div class="metric-item">
        <span class="label">公平性评级</span>
        <span class="value" :class="fairnessClass">{{ fairnessLevel }}</span>
      </div>
      <div class="metric-item" v-if="store.nationalMean > 0.4">
        <span class="label">警戒状态</span>
        <span class="value warning">超过0.4警戒线</span>
      </div>
    </div>

    <div class="metrics" v-if="store.currentIndicatorInfo.type === 'resource'">
      <div class="metric-item">
        <span class="label">全国均值</span>
        <span class="value">{{ store.nationalMean }} {{ store.currentIndicatorInfo.unit }}</span>
      </div>
      <div class="metric-item">
        <span class="label">极值比</span>
        <span class="value">{{ maxMinRatio }}</span>
      </div>
    </div>
  </el-card>
</template>

<script setup>
import { computed } from 'vue';
import { useAnalysisStore } from '@/stores/analysisStore.js';
import { InfoFilled } from '@element-plus/icons-vue';

const store = useAnalysisStore();

const fairnessLevel = computed(() => {
  const gini = store.nationalMean;
  if (gini <= 0.2) return '高度公平';
  if (gini <= 0.3) return '比较公平';
  if (gini <= 0.4) return '相对公平';
  return '差距较大';
});

const fairnessClass = computed(() => {
  const gini = store.nationalMean;
  if (gini <= 0.2) return 'excellent';
  if (gini <= 0.3) return 'good';
  if (gini <= 0.4) return 'normal';
  return 'warning';
});

const maxMinRatio = computed(() => {
  const data = store.filteredData;
  if (!data.length) return '-';
  const values = data.map(d => d[store.currentIndicator]);
  const max = Math.max(...values);
  const min = Math.min(...values);
  return min ? (max / min).toFixed(2) + ':1' : '-';
});
</script>

<style scoped>
.insight-card {
  margin-top: 20px;
  background: #f5f7fa;
  border: none;
}
.card-header {
  display: flex;
  align-items: center;
  gap: 8px;
  font-weight: bold;
  color: #409eff;
}
.insight-text {
  font-size: 13px;
  line-height: 1.6;
  color: #606266;
  text-align: justify;
}
.metrics {
  margin-top: 12px;
  padding-top: 12px;
  border-top: 1px dashed #dcdfe6;
}
.metric-item {
  display: flex;
  justify-content: space-between;
  margin-bottom: 8px;
  font-size: 13px;
}
.metric-item .label { color: #909399; }
.metric-item .value { font-weight: bold; color: #303133; }
.metric-item .value.excellent { color: #67c23a; }
.metric-item .value.good { color: #409eff; }
.metric-item .value.normal { color: #e6a23c; }
.metric-item .value.warning { color: #f56c6c; }
</style>