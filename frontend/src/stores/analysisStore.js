// src/stores/analysisStore.js
import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import { medicalData, indicators, years, provinceList } from '@/data/medicalData.js';

export const useAnalysisStore = defineStore('analysis', () => {
  // ========== 筛选条件 ==========
  const currentYear = ref(2023);
  const currentIndicator = ref('bedsPer1000');
  const regionFilter = ref('all'); // 'all' | '东部' | '中部' | '西部'
  const areaFilter = ref('all');   // 'all' | '南方' | '北方'
  const compareMode = ref(false);  // 是否开启对比（显示上年或全国均值）

  // ========== 计算属性：过滤后的数据 ==========
  const filteredData = computed(() => {
    return medicalData.filter(d => {
      const matchYear = d.year === currentYear.value;
      const matchRegion = regionFilter.value === 'all' || d.region === regionFilter.value;
      const matchArea = areaFilter.value === 'all' || d.area === areaFilter.value;
      return matchYear && matchRegion && matchArea;
    });
  });

  const currentIndicatorInfo = computed(() => 
    indicators.find(i => i.key === currentIndicator.value) || indicators[0]
  );

  // 按区域分组统计（用于东中西部对比）
  const regionStats = computed(() => {
    const stats = { '东部': [], '中部': [], '西部': [] };
    filteredData.value.forEach(d => {
      if (stats[d.region]) stats[d.region].push(d[currentIndicator.value]);
    });
    return Object.entries(stats).map(([region, values]) => ({
      region,
      mean: values.length ? Number((values.reduce((a, b) => a + b, 0) / values.length).toFixed(2)) : 0,
      max: values.length ? Math.max(...values) : 0,
      min: values.length ? Math.min(...values) : 0,
      count: values.length,
    }));
  });

  // 全国均值（用于对比）
  const nationalMean = computed(() => {
    const values = filteredData.value.map(d => d[currentIndicator.value]);
    return values.length ? Number((values.reduce((a, b) => a + b, 0) / values.length).toFixed(2)) : 0;
  });

  // 数据洞察（自动生成分析文本）
  const insight = computed(() => {
    const data = filteredData.value;
    if (!data.length) return '暂无数据';
    
    const values = data.map(d => d[currentIndicator.value]);
    const max = Math.max(...values);
    const min = Math.min(...values);
    const maxProv = data.find(d => d[currentIndicator.value] === max)?.province;
    const minProv = data.find(d => d[currentIndicator.value] === min)?.province;
    const indicator = currentIndicatorInfo.value;
    
    let text = '';
    if (indicator.type === 'resource') {
      text = `${currentYear.value}年，${maxProv}的${indicator.label}最高（${max}${indicator.unit}），${minProv}最低（${min}${indicator.unit}）。`;
      if (regionFilter.value === 'all') {
        text += `东部省份资源禀赋明显优于中西部，空间分异特征显著。`;
      }
    } else if (indicator.type === 'fairness') {
      text = `${currentYear.value}年基尼系数范围为 ${min} ~ ${max}，${maxProv}资源配置公平性相对较弱。`;
      if (max > 0.4) text += `部分地区已超过0.4警戒线，需重点关注。`;
      else text += `整体处于相对公平区间，但区域间差异依然存在。`;
    } else if (indicator.type === 'accessibility') {
      text = `${currentYear.value}年${minProv}可及性最优（${min}${indicator.unit}），${maxProv}相对薄弱。`;
      text += `西部及地广人稀地区平均可达时间仍高于全国平均水平。`;
    }
    return text;
  });

  return {
    currentYear,
    currentIndicator,
    regionFilter,
    areaFilter,
    compareMode,
    filteredData,
    currentIndicatorInfo,
    regionStats,
    nationalMean,
    insight,
    years,
    indicators,
    provinceList,
  };
});