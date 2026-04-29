<template>
  <div class="data-query-container">
    <!-- 查询条件面板 -->
    <div class="query-panel tech-card">
      <div class="corner top-left"></div>
      <div class="corner top-right"></div>
      <div class="corner bottom-left"></div>
      <div class="corner bottom-right"></div>
      
      <div class="panel-header">
        <div class="tech-title">查询条件</div>
      </div>
      
      <el-form :model="queryForm" inline class="tech-form">
        <el-form-item label="区域">
          <el-select
            v-model="queryForm.region"
            placeholder="选择省份"
            clearable
            class="tech-input"
            style="width: 180px;"
          >
            <el-option
              v-for="province in allProvinces"
              :key="province"
              :label="province"
              :value="province"
            />
          </el-select>
        </el-form-item>
        
        <el-form-item label="年份">
          <el-select v-model="queryForm.year" placeholder="选择年份" clearable class="tech-input">
            <el-option label="2023年" value="2023" />
            <el-option label="2022年" value="2022" />
            <el-option label="2021年" value="2021" />
            <el-option label="2020年" value="2020" />
          </el-select>
        </el-form-item>
        
        <el-form-item label="医院等级">
          <el-select v-model="queryForm.level" placeholder="选择等级" clearable class="tech-input">
            <el-option label="三级甲等" value="三级甲等" />
            <el-option label="三级乙等" value="三级乙等" />
            <el-option label="二级甲等" value="二级甲等" />
            <el-option label="二级乙等" value="二级乙等" />
            <el-option label="一级" value="一级" />
          </el-select>
        </el-form-item>
        
        <el-form-item label="机构类型">
          <el-select v-model="queryForm.type" placeholder="选择类型" clearable class="tech-input">
            <el-option label="综合医院" value="综合医院" />
            <el-option label="专科医院" value="专科医院" />
            <el-option label="中医院" value="中医院" />
            <el-option label="社区卫生服务中心" value="社区卫生服务中心" />
          </el-select>
        </el-form-item>
        
        <el-form-item label="关键词">
          <el-input v-model="queryForm.keyword" placeholder="输入机构名称" clearable class="tech-input" />
        </el-form-item>
        
        <el-form-item>
          <button class="tech-btn" @click="handleQuery">
            <el-icon><Search /></el-icon>查询
          </button>
          <button class="tech-btn" style="margin-left: 10px;" @click="handleReset">重置</button>
        </el-form-item>
      </el-form>
    </div>
    
    <!-- 查询结果面板 -->
    <div class="result-panel tech-card">
      <div class="corner top-left"></div>
      <div class="corner top-right"></div>
      <div class="corner bottom-left"></div>
      <div class="corner bottom-right"></div>
      
      <div class="panel-header">
        <div class="tech-title">查询结果</div>
        <button class="tech-btn" @click="exportData">
          <el-icon><Download /></el-icon>导出
        </button>
      </div>
      
      <el-tabs v-model="activeTab" class="tech-tabs">
        <el-tab-pane label="医疗机构" name="institutions">
          <div class="table-container">
            <table class="tech-table">
              <thead>
                <tr>
                  <th>机构名称</th>
                  <th>所属区域</th>
                  <th>等级</th>
                  <th>类型</th>
                  <th>床位数</th>
                  <th>医师数</th>
                  <th>地址</th>
                  <th>操作</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(item, index) in filteredInstitutionData" :key="index">
                  <td>{{ item.name }}</td>
                  <td>{{ item.region_name }}</td>
                  <td>
                    <span :class="['level-tag', getLevelClass(item.level)]">{{ item.level }}</span>
                  </td>
                  <td>{{ item.type }}</td>
                  <td class="number-cell">{{ item.beds?.toLocaleString() }}</td>
                  <td class="number-cell">{{ item.doctors?.toLocaleString() }}</td>
                  <td :title="item.address">{{ item.address }}</td>
                  <td>
                    <button class="tech-btn-small" @click="viewDetail(item)">详情</button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
          
          <div class="pagination-container">
            <el-pagination
              v-model:current-page="pagination.page"
              v-model:page-size="pagination.pageSize"
              :total="pagination.total"
              layout="total, sizes, prev, pager, next"
              @current-change="handlePageChange"
              @size-change="handleSizeChange"
            />
          </div>
        </el-tab-pane>
        
        <el-tab-pane label="资源统计" name="stats">
          <div class="table-container">
            <table class="tech-table">
              <thead>
                <tr>
                  <th>区域</th>
                  <th>年份</th>
                  <th>医院数</th>
                  <th>床位数</th>
                  <th>医师数</th>
                  <th>每千人口床位</th>
                  <th>每千人口医师</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(item, index) in filteredStatsData" :key="index">
                  <td>{{ item.region_name }}</td>
                  <td>{{ item.year }}</td>
                  <td class="number-cell">{{ item.hospital_count?.toLocaleString() }}</td>
                  <td class="number-cell">{{ item.bed_count?.toLocaleString() }}</td>
                  <td class="number-cell">{{ item.doctor_count?.toLocaleString() }}</td>
                  <td class="number-cell highlight">{{ item.beds_per_1000 }}</td>
                  <td class="number-cell highlight">{{ item.doctors_per_1000 }}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </el-tab-pane>
        
        <el-tab-pane label="人口数据" name="population">
          <div class="table-container">
            <table class="tech-table">
              <thead>
                <tr>
                  <th>区域</th>
                  <th>年份</th>
                  <th>总人口</th>
                  <th>城镇人口</th>
                  <th>农村人口</th>
                  <th>GDP(亿元)</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(item, index) in filteredPopulationData" :key="index">
                  <td>{{ item.region_name }}</td>
                  <td>{{ item.year }}</td>
                  <td class="number-cell">{{ item.total_population?.toLocaleString() }}</td>
                  <td class="number-cell">{{ item.urban_population?.toLocaleString() }}</td>
                  <td class="number-cell">{{ item.rural_population?.toLocaleString() }}</td>
                  <td class="number-cell highlight">{{ item.gdp?.toLocaleString() }}</td>
                </tr>
              </tbody>
            </table>
          </div>
        </el-tab-pane>
      </el-tabs>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, computed } from 'vue'
import { dataApi } from '@/api'
import { ElMessage } from 'element-plus'
import { Search, Download } from '@element-plus/icons-vue'

const activeTab = ref('institutions')
const loading = ref(false)

const queryForm = reactive({
  region: '',
  year: '',
  level: '',
  type: '',
  keyword: ''
})

// 中国所有省份
const allProvinces = [
  '北京市', '天津市', '上海市', '重庆市',
  '河北省', '山西省', '辽宁省', '吉林省', '黑龙江省',
  '江苏省', '浙江省', '安徽省', '福建省', '江西省', '山东省',
  '河南省', '湖北省', '湖南省', '广东省', '海南省',
  '四川省', '贵州省', '云南省', '陕西省', '甘肃省', '青海省',
  '台湾省', '内蒙古自治区', '广西壮族自治区', '西藏自治区',
  '宁夏回族自治区', '新疆维吾尔自治区'
]

// 生成所有省份的示例数据
const generateProvinceData = () => {
  const institutions = []
  const stats = []
  const population = []
  
  allProvinces.forEach((province, index) => {
    // 医疗机构数据
    institutions.push({
      name: `${province}人民医院`,
      region_name: province,
      level: index % 3 === 0 ? '三级甲等' : index % 3 === 1 ? '二级甲等' : '一级',
      type: index % 2 === 0 ? '综合医院' : '专科医院',
      beds: 500 + Math.floor(Math.random() * 2000),
      doctors: 300 + Math.floor(Math.random() * 1500),
      address: `${province}市中心区健康路${index + 1}号`
    })
    
    // 资源统计数据
    const hospitalCount = 100 + Math.floor(Math.random() * 800)
    const bedCount = hospitalCount * 80 + Math.floor(Math.random() * 50000)
    const doctorCount = Math.floor(bedCount * 0.6)
    const populationNum = 10000000 + Math.floor(Math.random() * 90000000)
    
    stats.push({
      region_name: province,
      year: 2023,
      hospital_count: hospitalCount,
      bed_count: bedCount,
      doctor_count: doctorCount,
      beds_per_1000: (bedCount / (populationNum / 1000)).toFixed(1),
      doctors_per_1000: (doctorCount / (populationNum / 1000)).toFixed(1)
    })
    
    // 人口数据
    const urbanPop = Math.floor(populationNum * (0.4 + Math.random() * 0.4))
    population.push({
      region_name: province,
      year: 2023,
      total_population: populationNum,
      urban_population: urbanPop,
      rural_population: populationNum - urbanPop,
      gdp: 1000 + Math.floor(Math.random() * 40000)
    })
  })
  
  return { institutions, stats, population }
}

const { institutions: allInstitutionData, stats: allStatsData, population: allPopulationData } = generateProvinceData()

const pagination = reactive({
  page: 1,
  pageSize: 20,
  total: 0
})

// 过滤后的数据
const filteredInstitutionData = computed(() => {
  let data = [...allInstitutionData]
  if (queryForm.region) {
    data = data.filter(item => item.region_name === queryForm.region)
  }
  if (queryForm.level) {
    data = data.filter(item => item.level === queryForm.level)
  }
  if (queryForm.type) {
    data = data.filter(item => item.type === queryForm.type)
  }
  if (queryForm.keyword) {
    data = data.filter(item => item.name.includes(queryForm.keyword))
  }
  pagination.total = data.length
  return data
})

const filteredStatsData = computed(() => {
  let data = [...allStatsData]
  if (queryForm.region) {
    data = data.filter(item => item.region_name === queryForm.region)
  }
  return data
})

const filteredPopulationData = computed(() => {
  let data = [...allPopulationData]
  if (queryForm.region) {
    data = data.filter(item => item.region_name === queryForm.region)
  }
  return data
})

const getLevelClass = (level) => {
  if (level?.includes('三级甲等')) return 'level-3a'
  if (level?.includes('三级')) return 'level-3'
  if (level?.includes('二级')) return 'level-2'
  return 'level-1'
}

const handleQuery = () => {
  ElMessage.success('查询成功')
}

const handleReset = () => {
  queryForm.region = ''
  queryForm.year = ''
  queryForm.level = ''
  queryForm.type = ''
  queryForm.keyword = ''
}

const handlePageChange = (page) => {
  pagination.page = page
}

const handleSizeChange = (size) => {
  pagination.pageSize = size
}

const exportData = () => {
  ElMessage.success('数据导出成功')
}

const viewDetail = (row) => {
  console.log('查看详情:', row)
}
</script>

<style scoped>
@import '@/styles/tech-theme.css';

.data-query-container {
  padding: 20px;
  min-height: calc(100vh - 170px);
}

.query-panel {
  margin-bottom: 20px;
  padding: 20px;
}

.result-panel {
  padding: 20px;
}

.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

/* 表单样式 */
:deep(.tech-form .el-form-item__label) {
  color: var(--tech-cyan);
}

:deep(.tech-input .el-input__wrapper) {
  background: rgba(0, 0, 0, 0.3);
  border: 1px solid rgba(0, 212, 255, 0.3);
  box-shadow: none;
}

:deep(.tech-input .el-input__inner) {
  color: #fff;
}

/* 表格样式 */
.table-container {
  overflow-x: auto;
  margin-bottom: 20px;
}

.tech-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 14px;
}

.tech-table th {
  background: rgba(0, 212, 255, 0.1);
  color: var(--tech-cyan);
  padding: 12px;
  text-align: left;
  border-bottom: 1px solid rgba(0, 212, 255, 0.3);
  font-weight: 500;
}

.tech-table td {
  padding: 12px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  color: rgba(255, 255, 255, 0.8);
}

.tech-table tr:hover td {
  background: rgba(0, 212, 255, 0.05);
}

.number-cell {
  text-align: right;
  font-family: 'DIN Alternate', monospace;
}

.number-cell.highlight {
  color: var(--tech-cyan);
  font-weight: bold;
}

/* 等级标签 */
.level-tag {
  display: inline-block;
  padding: 2px 8px;
  border-radius: 3px;
  font-size: 12px;
  border: 1px solid;
}

.level-tag.level-3a {
  background: rgba(255, 51, 102, 0.1);
  border-color: var(--tech-red);
  color: var(--tech-red);
}

.level-tag.level-3 {
  background: rgba(255, 204, 0, 0.1);
  border-color: var(--tech-yellow);
  color: var(--tech-yellow);
}

.level-tag.level-2 {
  background: rgba(0, 212, 255, 0.1);
  border-color: var(--tech-cyan);
  color: var(--tech-cyan);
}

.level-tag.level-1 {
  background: rgba(0, 255, 136, 0.1);
  border-color: var(--tech-green);
  color: var(--tech-green);
}

/* 小按钮 */
.tech-btn-small {
  background: rgba(0, 212, 255, 0.1);
  border: 1px solid var(--tech-cyan);
  color: var(--tech-cyan);
  padding: 4px 12px;
  border-radius: 3px;
  cursor: pointer;
  font-size: 12px;
  transition: all 0.3s ease;
}

.tech-btn-small:hover {
  background: rgba(0, 212, 255, 0.2);
}

/* 分页 */
.pagination-container {
  display: flex;
  justify-content: flex-end;
  padding-top: 10px;
}

/* Tab样式覆盖 */
:deep(.tech-tabs .el-tabs__header) {
  border-bottom: 1px solid rgba(0, 212, 255, 0.2);
  margin-bottom: 20px;
}

:deep(.tech-tabs .el-tabs__item) {
  color: rgba(255, 255, 255, 0.6);
  font-size: 15px;
  padding: 0 24px;
}

:deep(.tech-tabs .el-tabs__item.is-active) {
  color: var(--tech-cyan);
}

:deep(.tech-tabs .el-tabs__active-bar) {
  background: var(--tech-cyan);
}
</style>