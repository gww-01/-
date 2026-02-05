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
          <el-cascader
            v-model="queryForm.region"
            :options="regionOptions"
            placeholder="选择区域"
            clearable
            class="tech-input"
          />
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
                <tr v-for="(item, index) in institutionData" :key="index">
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
                <tr v-for="(item, index) in statsData" :key="index">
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
                <tr v-for="(item, index) in populationData" :key="index">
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
import { ref, reactive, onMounted } from 'vue'
import { dataApi } from '@/api'
import { ElMessage } from 'element-plus'
import { Search, Download } from '@element-plus/icons-vue'

const activeTab = ref('institutions')
const loading = ref(false)

const queryForm = reactive({
  region: [],
  year: '',
  level: '',
  type: '',
  keyword: ''
})

const regionOptions = ref([
  { value: '11', label: '北京市' },
  { value: '12', label: '天津市' },
  { value: '31', label: '上海市' },
  { value: '44', label: '广东省' }
])

const pagination = reactive({
  page: 1,
  pageSize: 20,
  total: 0
})

const institutionData = ref([
  {
    name: '北京协和医院',
    region_name: '北京市',
    level: '三级甲等',
    type: '综合医院',
    beds: 2000,
    doctors: 3500,
    address: '北京市东城区帅府园1号'
  },
  {
    name: '上海瑞金医院',
    region_name: '上海市',
    level: '三级甲等',
    type: '综合医院',
    beds: 1800,
    doctors: 2800,
    address: '上海市黄浦区瑞金二路197号'
  }
])

const statsData = ref([
  {
    region_name: '北京市',
    year: 2023,
    hospital_count: 650,
    bed_count: 125000,
    doctor_count: 85000,
    beds_per_1000: 5.8,
    doctors_per_1000: 3.9
  },
  {
    region_name: '上海市',
    year: 2023,
    hospital_count: 520,
    bed_count: 98000,
    doctor_count: 72000,
    beds_per_1000: 5.6,
    doctors_per_1000: 3.7
  }
])

const populationData = ref([
  {
    region_name: '北京市',
    year: 2023,
    total_population: 21840000,
    urban_population: 19160000,
    rural_population: 2680000,
    gdp: 43760
  },
  {
    region_name: '上海市',
    year: 2023,
    total_population: 24870000,
    urban_population: 22180000,
    rural_population: 2690000,
    gdp: 47218
  }
])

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
  queryForm.region = []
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
}

:deep(.tech-tabs .el-tabs__item.is-active) {
  color: var(--tech-cyan);
}

:deep(.tech-tabs .el-tabs__active-bar) {
  background: var(--tech-cyan);
}
</style>
