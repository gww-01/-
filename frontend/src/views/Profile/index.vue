<template>
  <div class="profile-container">
    <h1 class="page-title">个人中心</h1>
    
    <div class="profile-grid">
      <!-- 用户信息 -->
      <div class="info-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="card-header">
          <span class="tech-title">用户信息</span>
        </div>
        
        <div class="user-info">
          <div class="avatar">
            <el-icon><UserFilled /></el-icon>
          </div>
          <div class="info-details">
            <div class="info-item">
              <span class="label">用户名:</span>
              <span class="value">{{ userInfo.username }}</span>
            </div>
            <div class="info-item">
              <span class="label">角色:</span>
              <span class="value" :class="userInfo.role === 'admin' ? 'admin' : 'user'">
                {{ userInfo.role === 'admin' ? '管理员' : '普通用户' }}
              </span>
            </div>
            <div class="info-item">
              <span class="label">上次登录:</span>
              <span class="value">{{ userInfo.lastLogin }}</span>
            </div>
          </div>
        </div>
      </div>
      
      <!-- 历史记录 -->
      <div class="history-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="card-header">
          <span class="tech-title">历史记录</span>
        </div>
        
        <div class="history-list">
          <div class="history-item" v-for="(item, index) in historyRecords" :key="index">
            <div class="history-icon">
              <el-icon><component :is="item.icon" /></el-icon>
            </div>
            <div class="history-info">
              <div class="history-title">{{ item.title }}</div>
              <div class="history-time">{{ item.time }}</div>
            </div>
          </div>
        </div>
      </div>
      
      <!-- 报告下载 -->
      <div class="report-card tech-card">
        <div class="corner top-left"></div>
        <div class="corner top-right"></div>
        <div class="corner bottom-left"></div>
        <div class="corner bottom-right"></div>
        
        <div class="card-header">
          <span class="tech-title">报告下载</span>
        </div>
        
        <div class="report-list">
          <div class="report-item" v-for="(item, index) in reports" :key="index">
            <div class="report-info">
              <el-icon><Document /></el-icon>
              <div class="report-details">
                <div class="report-name">{{ item.name }}</div>
                <div class="report-desc">{{ item.desc }}</div>
              </div>
            </div>
            <el-button type="primary" size="small" class="download-btn" @click="downloadReport(item)">
              <el-icon><Download /></el-icon>
              下载
            </el-button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { UserFilled, Document, Download, Clock, DataLine, MapLocation, TrendCharts, ScaleToOriginal, Location } from '@element-plus/icons-vue'

const userInfo = ref({
  username: 'user001',
  role: 'user',
  lastLogin: '2026-04-20 14:30:00'
})

const historyRecords = ref([
  { title: '查看医疗资源分布地图', time: '2026-04-20 14:25:00', icon: MapLocation },
  { title: '公平性评估分析', time: '2026-04-20 13:20:00', icon: ScaleToOriginal },
  { title: '时空热点分析', time: '2026-04-19 16:45:00', icon: TrendCharts },
  { title: '下载分析报告', time: '2026-04-19 10:30:00', icon: Document },
  { title: '查看数据查询', time: '2026-04-18 15:20:00', icon: DataLine }
])

const reports = ref([
  { name: '2023年度医疗资源分析报告', desc: '包含公平性、可及性综合分析', type: 'pdf' },
  { name: '各省份医疗资源统计', desc: '按地区分布的详细数据', type: 'excel' },
  { name: '医疗荒漠区域专题报告', desc: '重点关注区域分析', type: 'pdf' },
  { name: '时空演变趋势分析', desc: '近5年变化趋势', type: 'pdf' }
])

const downloadReport = (report) => {
  console.log('下载报告:', report.name)
  alert(`正在下载: ${report.name}`)
}
</script>

<style scoped>
@import '@/styles/tech-theme.css';

.profile-container {
  padding: 20px;
}

.page-title {
  margin-bottom: 20px;
  font-size: 24px;
  color: var(--tech-cyan);
}

.profile-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}

.info-card,
.history-card,
.report-card {
  padding: 20px;
  position: relative;
}

.card-header {
  margin-bottom: 20px;
}

.user-info {
  display: flex;
  align-items: center;
  gap: 30px;
}

.avatar {
  width: 80px;
  height: 80px;
  border-radius: 50%;
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(0, 119, 255, 0.3));
  border: 2px solid var(--tech-cyan);
  display: flex;
  align-items: center;
  justify-content: center;
}

.avatar .el-icon {
  font-size: 40px;
  color: var(--tech-cyan);
}

.info-details {
  flex: 1;
}

.info-item {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 10px 0;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.info-item .label {
  color: var(--tech-text-muted);
  font-size: 14px;
  min-width: 80px;
}

.info-item .value {
  color: var(--tech-text-primary);
  font-size: 14px;
  font-weight: 500;
}

.info-item .value.admin {
  color: var(--tech-red);
}

.info-item .value.user {
  color: var(--tech-cyan);
}

.history-list,
.report-list {
  max-height: 300px;
  overflow-y: auto;
}

.history-item {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 12px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  transition: all 0.3s ease;
}

.history-item:hover {
  background: rgba(0, 212, 255, 0.05);
}

.history-icon {
  width: 40px;
  height: 40px;
  border-radius: 8px;
  background: rgba(0, 212, 255, 0.1);
  display: flex;
  align-items: center;
  justify-content: center;
}

.history-icon .el-icon {
  color: var(--tech-cyan);
  font-size: 20px;
}

.history-info {
  flex: 1;
}

.history-title {
  color: var(--tech-text-primary);
  font-size: 14px;
  margin-bottom: 4px;
}

.history-time {
  color: var(--tech-text-muted);
  font-size: 12px;
}

.report-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 15px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  transition: all 0.3s ease;
}

.report-item:hover {
  background: rgba(0, 212, 255, 0.05);
}

.report-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.report-info .el-icon {
  font-size: 24px;
  color: var(--tech-cyan);
}

.report-details {
  flex: 1;
}

.report-name {
  color: var(--tech-text-primary);
  font-size: 14px;
  margin-bottom: 4px;
}

.report-desc {
  color: var(--tech-text-muted);
  font-size: 12px;
}

.download-btn {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(0, 119, 255, 0.3));
  border: 1px solid var(--tech-cyan);
  color: var(--tech-cyan);
}

.download-btn:hover {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.5), rgba(0, 119, 255, 0.5));
}
</style>