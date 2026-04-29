<!-- src/components/ChartBox.vue -->
<template>
  <div class="chart-box">
    <div class="chart-header">
      <span class="title">{{ title }}</span>
      <el-tag size="small" type="info">{{ store.currentYear }}</el-tag>
    </div>
    <div class="chart-body">
      <slot />
    </div>
  </div>
</template>

<script setup>
import { useAnalysisStore } from '@/stores/analysisStore.js';
const store = useAnalysisStore();

defineProps({
  title: { type: String, required: true }
});
</script>

<style scoped>
.chart-box {
  background: #fff;
  border: 1px solid #ebeef5;
  border-radius: 4px;
  padding: 12px;
  height: 100%;
}
.chart-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
  padding-bottom: 8px;
  border-bottom: 1px solid #f2f6fc;
}
.title {
  font-size: 14px;
  font-weight: bold;
  color: #303133;
}
.chart-body {
  height: calc(100% - 36px);
}
</style>