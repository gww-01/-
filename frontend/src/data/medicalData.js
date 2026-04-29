// src/data/medicalData.js

const provinces = [
  { name: '北京', code: '110000', region: '东部', area: '北方', lat: 39.9, lng: 116.4 },
  { name: '天津', code: '120000', region: '东部', area: '北方', lat: 39.1, lng: 117.2 },
  { name: '河北', code: '130000', region: '东部', area: '北方', lat: 38.0, lng: 114.5 },
  { name: '山西', code: '140000', region: '中部', area: '北方', lat: 37.8, lng: 112.5 },
  { name: '内蒙古', code: '150000', region: '西部', area: '北方', lat: 40.8, lng: 111.7 },
  { name: '辽宁', code: '210000', region: '东部', area: '北方', lat: 41.8, lng: 123.4 },
  { name: '吉林', code: '220000', region: '中部', area: '北方', lat: 43.8, lng: 125.3 },
  { name: '黑龙江', code: '230000', region: '中部', area: '北方', lat: 45.8, lng: 126.5 },
  { name: '上海', code: '310000', region: '东部', area: '南方', lat: 31.2, lng: 121.5 },
  { name: '江苏', code: '320000', region: '东部', area: '南方', lat: 32.0, lng: 118.8 },
  { name: '浙江', code: '330000', region: '东部', area: '南方', lat: 30.3, lng: 120.2 },
  { name: '安徽', code: '340000', region: '中部', area: '南方', lat: 31.8, lng: 117.3 },
  { name: '福建', code: '350000', region: '东部', area: '南方', lat: 26.1, lng: 119.3 },
  { name: '江西', code: '360000', region: '中部', area: '南方', lat: 28.7, lng: 115.9 },
  { name: '山东', code: '370000', region: '东部', area: '北方', lat: 36.7, lng: 117.0 },
  { name: '河南', code: '410000', region: '中部', area: '北方', lat: 34.8, lng: 113.6 },
  { name: '湖北', code: '420000', region: '中部', area: '南方', lat: 30.6, lng: 114.3 },
  { name: '湖南', code: '430000', region: '中部', area: '南方', lat: 28.2, lng: 112.9 },
  { name: '广东', code: '440000', region: '东部', area: '南方', lat: 23.1, lng: 113.3 },
  { name: '广西', code: '450000', region: '西部', area: '南方', lat: 22.8, lng: 108.3 },
  { name: '海南', code: '460000', region: '东部', area: '南方', lat: 20.0, lng: 110.3 },
  { name: '重庆', code: '500000', region: '西部', area: '南方', lat: 29.6, lng: 106.5 },
  { name: '四川', code: '510000', region: '西部', area: '南方', lat: 30.7, lng: 104.1 },
  { name: '贵州', code: '520000', region: '西部', area: '南方', lat: 26.6, lng: 106.7 },
  { name: '云南', code: '530000', region: '西部', area: '南方', lat: 25.0, lng: 102.7 },
  { name: '西藏', code: '540000', region: '西部', area: '南方', lat: 29.7, lng: 91.1 },
  { name: '陕西', code: '610000', region: '西部', area: '北方', lat: 34.3, lng: 108.9 },
  { name: '甘肃', code: '620000', region: '西部', area: '北方', lat: 36.1, lng: 103.8 },
  { name: '青海', code: '630000', region: '西部', area: '北方', lat: 36.6, lng: 101.8 },
  { name: '宁夏', code: '640000', region: '西部', area: '北方', lat: 38.5, lng: 106.3 },
  { name: '新疆', code: '650000', region: '西部', area: '北方', lat: 43.8, lng: 87.6 },
];

const baseValues = {
  '北京': { beds: 5.5, doctors: 4.8, nurses: 5.5, institutions: 1200, gini: 0.18, accessibility: 92 },
  '上海': { beds: 5.8, doctors: 5.2, nurses: 5.8, institutions: 900, gini: 0.16, accessibility: 94 },
  '天津': { beds: 4.8, doctors: 4.2, nurses: 4.5, institutions: 700, gini: 0.20, accessibility: 88 },
  '重庆': { beds: 4.5, doctors: 3.2, nurses: 3.8, institutions: 1100, gini: 0.22, accessibility: 75 },
  '江苏': { beds: 5.2, doctors: 3.5, nurses: 4.2, institutions: 3500, gini: 0.19, accessibility: 85 },
  '浙江': { beds: 5.0, doctors: 3.8, nurses: 4.5, institutions: 2800, gini: 0.18, accessibility: 87 },
  '广东': { beds: 4.2, doctors: 3.0, nurses: 3.5, institutions: 5200, gini: 0.24, accessibility: 78 },
  '山东': { beds: 4.8, doctors: 3.4, nurses: 3.9, institutions: 4800, gini: 0.21, accessibility: 80 },
  '河南': { beds: 4.5, doctors: 2.8, nurses: 3.2, institutions: 4200, gini: 0.23, accessibility: 72 },
  '四川': { beds: 4.8, doctors: 3.0, nurses: 3.4, institutions: 4500, gini: 0.25, accessibility: 68 },
  '湖北': { beds: 4.6, doctors: 3.1, nurses: 3.6, institutions: 3600, gini: 0.22, accessibility: 76 },
  '湖南': { beds: 4.4, doctors: 2.9, nurses: 3.3, institutions: 3400, gini: 0.23, accessibility: 74 },
  '河北': { beds: 4.3, doctors: 2.7, nurses: 3.0, institutions: 3800, gini: 0.24, accessibility: 73 },
  '安徽': { beds: 4.2, doctors: 2.6, nurses: 2.9, institutions: 3100, gini: 0.24, accessibility: 71 },
  '辽宁': { beds: 5.0, doctors: 3.3, nurses: 3.8, institutions: 3600, gini: 0.20, accessibility: 79 },
  '福建': { beds: 4.0, doctors: 2.8, nurses: 3.2, institutions: 2400, gini: 0.22, accessibility: 77 },
  '陕西': { beds: 4.7, doctors: 3.2, nurses: 3.7, institutions: 3300, gini: 0.23, accessibility: 70 },
  '云南': { beds: 4.0, doctors: 2.4, nurses: 2.8, institutions: 2600, gini: 0.27, accessibility: 58 },
  '广西': { beds: 3.8, doctors: 2.3, nurses: 2.7, institutions: 2300, gini: 0.26, accessibility: 62 },
  '江西': { beds: 4.1, doctors: 2.5, nurses: 2.9, institutions: 2700, gini: 0.24, accessibility: 69 },
  '山西': { beds: 4.5, doctors: 3.0, nurses: 3.4, institutions: 2900, gini: 0.22, accessibility: 75 },
  '吉林': { beds: 4.8, doctors: 3.2, nurses: 3.6, institutions: 2500, gini: 0.21, accessibility: 78 },
  '黑龙江': { beds: 4.9, doctors: 3.1, nurses: 3.5, institutions: 3200, gini: 0.22, accessibility: 76 },
  '贵州': { beds: 3.8, doctors: 2.3, nurses: 2.6, institutions: 2100, gini: 0.28, accessibility: 55 },
  '甘肃': { beds: 4.2, doctors: 2.6, nurses: 2.9, institutions: 1900, gini: 0.26, accessibility: 52 },
  '内蒙古': { beds: 4.6, doctors: 3.3, nurses: 3.5, institutions: 2400, gini: 0.25, accessibility: 48 },
  '新疆': { beds: 4.5, doctors: 2.9, nurses: 3.2, institutions: 2200, gini: 0.26, accessibility: 45 },
  '海南': { beds: 3.5, doctors: 2.5, nurses: 2.8, institutions: 800, gini: 0.25, accessibility: 65 },
  '宁夏': { beds: 4.0, doctors: 2.8, nurses: 3.0, institutions: 600, gini: 0.24, accessibility: 60 },
  '青海': { beds: 4.2, doctors: 2.9, nurses: 3.1, institutions: 700, gini: 0.27, accessibility: 42 },
  '西藏': { beds: 3.2, doctors: 2.1, nurses: 2.0, institutions: 300, gini: 0.30, accessibility: 35 },
};

function generateData() {
  const data = [];
  for (let year = 2014; year <= 2023; year++) {
    const yearFactor = (year - 2014) * 0.03; // 每年增长3%左右
    const giniFactor = (year - 2014) * 0.008; // 公平性逐年改善
    
    provinces.forEach(p => {
      const base = baseValues[p.name];
      const regionFactor = p.region === '东部' ? 1.0 : p.region === '中部' ? 0.85 : 0.72;
      
      data.push({
        year,
        province: p.name,
        code: p.code,
        region: p.region,
        area: p.area,
        lat: p.lat,
        lng: p.lng,
        // 资源指标（每千人）
        bedsPer1000: Number((base.beds * (1 + yearFactor) * regionFactor / 0.85).toFixed(2)),
        doctorsPer1000: Number((base.doctors * (1 + yearFactor * 0.8) * regionFactor / 0.85).toFixed(2)),
        nursesPer1000: Number((base.nurses * (1 + yearFactor * 0.9) * regionFactor / 0.85).toFixed(2)),
        institutions: Math.round(base.institutions * (1 + yearFactor * 0.5)),
        // 公平性指标
        gini: Number(Math.max(0.12, base.gini - giniFactor).toFixed(3)),
        theil: Number((Math.max(0.12, base.gini - giniFactor) * 0.45).toFixed(3)),
        cv: Number((Math.max(0.12, base.gini - giniFactor) * 1.2).toFixed(3)),
        // 可及性指标
        accessibilityScore: Math.min(98, Math.round(base.accessibility + year * 1.2)),
        avgDistance: Number(Math.max(1.5, 8 - base.accessibility / 12 - yearFactor * 2).toFixed(1)), // km
        avgTime: Math.round(Math.max(8, 60 - base.accessibility * 0.5 - yearFactor * 3)), // 分钟
        // 影响因素
        gdpPerCapita: Math.round(30000 + Math.random() * 80000 + (p.region === '东部' ? 40000 : 0)),
        agingRate: Number((8 + Math.random() * 6 + (p.name === '辽宁' || p.name === '上海' ? 4 : 0)).toFixed(1)),
        population: Math.round(500 + Math.random() * 9000),
      });
    });
  }
  return data;
}

export const medicalData = generateData();
export const provinceList = provinces;
export const years = Array.from({ length: 10 }, (_, i) => 2014 + i);

// 指标配置（用于下拉选择和图例）
export const indicators = [
  { key: 'bedsPer1000', label: '每千人床位数', unit: '张', type: 'resource' },
  { key: 'doctorsPer1000', label: '每千人医生数', unit: '人', type: 'resource' },
  { key: 'nursesPer1000', label: '每千人护士数', unit: '人', type: 'resource' },
  { key: 'institutions', label: '医疗机构数', unit: '个', type: 'resource' },
  { key: 'gini', label: '基尼系数', unit: '', type: 'fairness' },
  { key: 'theil', label: '泰尔指数', unit: '', type: 'fairness' },
  { key: 'cv', label: '变异系数', unit: '', type: 'fairness' },
  { key: 'accessibilityScore', label: '可及性评分', unit: '分', type: 'accessibility' },
  { key: 'avgDistance', label: '平均最近距离', unit: 'km', type: 'accessibility' },
  { key: 'avgTime', label: '平均可达时间', unit: 'min', type: 'accessibility' },
];

// 获取某年某指标数据
export function getDataByYear(year, indicatorKey) {
  return medicalData.filter(d => d.year === year);
}

// 获取某省某指标时序
export function getTimeSeries(province, indicatorKey) {
  return medicalData
    .filter(d => d.province === province)
    .sort((a, b) => a.year - b.year)
    .map(d => ({ year: d.year, value: d[indicatorKey] }));
}