<!-- src/components/FilterPanel.vue -->
<template>
  <div class="filter-panel">
    <h3 class="panel-title">分析条件</h3>
    
    <div class="filter-item">
      <label>年份</label>
      <el-slider v-model="store.currentYear" :min="2014" :max="2023" :step="1" show-stops />
      <div class="year-display">{{ store.currentYear }}年</div>
    </div>

    <div class="filter-item">
      <label>分析指标</label>
      <el-select v-model="store.currentIndicator" style="width: 100%">
        <el-option-group label="资源总量指标">
          <el-option 
            v-for="item in resourceIndicators" 
            :key="item.key" 
            :label="item.label" 
            :value="item.key" 
          />
        </el-option-group>
        <el-option-group label="公平性指标">
          <el-option 
            v-for="item in fairnessIndicators" 
            :key="item.key" 
            :label="item.label" 
            :value="item.key" 
          />
        </el-option-group>
        <el-option-group label="可及性指标">
          <el-option 
            v-for="item in accessibilityIndicators" 
            :key="item.key" 
            :label="item.label" 
            :value="item.key" 
          />
        </el-option-group>
      </el-select>
    </div>

    <div class="filter-item">
      <label>区域范围</label>
      <el-radio-group v-model="store.regionFilter">
        <el-radio-button label="all">全国</el-radio-button>
        <el-radio-button label="东部">东部</el-radio-button>
        <el-radio-button label="中部">中部</el-radio-button>
        <el-radio-button label="西部">西部</el-radio-button>
      </el-radio-group>
    </div>

    <div class="filter-item">
      <label>南北划分</label>
      <el-radio-group v-model="store.areaFilter">
        <el-radio-button label="all">全部</el-radio-button>
        <el-radio-button label="南方">南方</el-radio-button>
        <el-radio-button label="北方">北方</el-radio-button>
      </el-radio-group>
    </div>

    <div class="filter-item">
      <el-checkbox v-model="store.compareMode">显示全国均值对比</el-checkbox>
    </div>

    <!-- 数据洞察卡片 -->
    <InsightCard />
  </div>
</template>

<script setup>
import { computed } from 'vue';
import { useAnalysisStore } from '@/stores/analysisStore.js';
import InsightCard from './InsightCard.vue';

const store = useAnalysisStore();

const resourceIndicators = computed(() => store.indicators.filter(i => i.type === 'resource'));
const fairnessIndicators = computed(() => store.indicators.filter(i => i.type === 'fairness'));
const accessibilityIndicators = computed(() => store.indicators.filter(i => i.type === 'accessibility'));
</script>

<style scoped>
.filter-panel {
  width: 280px;
  padding: 20px;
  background: #fff;
  border-right: 1px solid #e4e7ed;
  height: 100%;
  overflow-y: auto;
}
.panel-title {
  font-size: 18px;
  font-weight: bold;
  margin-bottom: 20px;
  color: #303133;
}
.filter-item {
  margin-bottom: 24px;
}
.filter-item label {
  display: block;
  margin-bottom: 8px;
  font-size: 14px;
  color: #606266;
  font-weight: 500;
}
.year-display {
  text-align: center;
  color: #409eff;
  font-weight: bold;
  margin-top: 8px;
}
</style>