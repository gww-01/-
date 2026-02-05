<template>
  <div class="app-container tech-grid-bg">
    <!-- 顶部标题栏 -->
    <header class="tech-header">
      <div class="header-decoration left"></div>
      <div class="header-title">
        <h1>医疗公平性与可及性分析平台</h1>
        <div class="header-subtitle">Medical Equity and Accessibility Analysis Platform</div>
      </div>
      <div class="header-decoration right"></div>
      
      <div class="header-controls">
        <div class="control-item">
          <span class="label">年份</span>
          <el-select v-model="selectedYear" size="small" class="tech-select">
            <el-option label="2023年" value="2023" />
            <el-option label="2022年" value="2022" />
            <el-option label="2021年" value="2021" />
            <el-option label="2020年" value="2020" />
          </el-select>
        </div>
        <div class="control-item">
          <span class="label">区域</span>
          <el-select v-model="selectedRegion" size="small" class="tech-select">
            <el-option label="全国" value="" />
            <el-option label="东部地区" value="east" />
            <el-option label="中部地区" value="central" />
            <el-option label="西部地区" value="west" />
          </el-select>
        </div>
      </div>
    </header>
    
    <!-- 导航菜单 -->
    <nav class="tech-nav">
      <router-link 
        v-for="item in menuItems" 
        :key="item.path"
        :to="item.path"
        :class="['nav-item', { active: $route.path === item.path }]"
      >
        <el-icon><component :is="item.icon" /></el-icon>
        <span>{{ item.name }}</span>
      </router-link>
    </nav>
    
    <!-- 主内容区 -->
    <main class="tech-main">
      <router-view v-slot="{ Component }">
        <transition name="fade" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>
    
    <!-- 底部装饰 -->
    <footer class="tech-footer">
      <div class="footer-line"></div>
      <div class="footer-text">中国医疗资源时空分析平台 © 2024</div>
    </footer>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { 
  DataLine, Search, MapLocation, TrendCharts, 
  ScaleToOriginal, Location, Calendar, Setting 
} from '@element-plus/icons-vue'

const selectedYear = ref('2023')
const selectedRegion = ref('')

const menuItems = [
  { path: '/dashboard', name: '资源面板', icon: DataLine },
  { path: '/data-query', name: '数据查询', icon: Search },
  { path: '/map', name: '医疗制图', icon: MapLocation },
  { path: '/spatial', name: '时空分析', icon: TrendCharts },
  { path: '/prediction', name: '预测演化', icon: Calendar },
  { path: '/equity', name: '公平评估', icon: ScaleToOriginal },
  { path: '/accessibility', name: '可及性分析', icon: Location },
  { path: '/optimization', name: '优化布局', icon: Setting }
]
</script>

<style>
@import '@/styles/tech-theme.css';

.app-container {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  background: var(--tech-bg-primary);
}

/* 头部样式 */
.tech-header {
  height: 80px;
  background: linear-gradient(180deg, rgba(10, 22, 40, 0.95) 0%, rgba(13, 31, 53, 0.9) 100%);
  border-bottom: 1px solid rgba(0, 212, 255, 0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  position: relative;
  padding: 0 30px;
}

.header-decoration {
  position: absolute;
  width: 300px;
  height: 2px;
  background: linear-gradient(90deg, transparent, var(--tech-cyan), transparent);
  top: 50%;
}

.header-decoration.left {
  left: 50px;
}

.header-decoration.right {
  right: 50px;
}

.header-title {
  text-align: center;
}

.header-title h1 {
  font-size: 32px;
  font-weight: bold;
  background: linear-gradient(180deg, #ffffff 0%, var(--tech-cyan) 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  margin: 0;
  letter-spacing: 4px;
}

.header-subtitle {
  font-size: 12px;
  color: var(--tech-text-muted);
  margin-top: 5px;
  letter-spacing: 2px;
}

.header-controls {
  position: absolute;
  right: 30px;
  display: flex;
  gap: 20px;
}

.control-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.control-item .label {
  color: var(--tech-cyan);
  font-size: 14px;
}

/* 导航菜单 */
.tech-nav {
  height: 50px;
  background: rgba(13, 31, 53, 0.8);
  border-bottom: 1px solid rgba(0, 212, 255, 0.2);
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 10px;
  padding: 0 20px;
}

.nav-item {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 20px;
  color: var(--tech-text-secondary);
  text-decoration: none;
  border-radius: 4px;
  transition: all 0.3s ease;
  border: 1px solid transparent;
  font-size: 14px;
}

.nav-item:hover {
  background: rgba(0, 212, 255, 0.1);
  color: var(--tech-cyan);
  border-color: rgba(0, 212, 255, 0.3);
}

.nav-item.active {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(0, 119, 255, 0.2));
  color: var(--tech-cyan);
  border-color: var(--tech-cyan);
  box-shadow: 0 0 15px rgba(0, 212, 255, 0.3);
}

.nav-item .el-icon {
  font-size: 16px;
}

/* 主内容区 */
.tech-main {
  flex: 1;
  padding: 20px;
  overflow-y: auto;
}

/* 底部 */
.tech-footer {
  height: 40px;
  background: rgba(10, 22, 40, 0.9);
  border-top: 1px solid rgba(0, 212, 255, 0.2);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  position: relative;
}

.footer-line {
  position: absolute;
  top: 0;
  left: 50%;
  transform: translateX(-50%);
  width: 500px;
  height: 1px;
  background: linear-gradient(90deg, transparent, var(--tech-cyan), transparent);
}

.footer-text {
  font-size: 12px;
  color: var(--tech-text-muted);
}

/* 过渡动画 */
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.3s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

/* Element Plus 样式覆盖 */
:deep(.el-select .el-input__wrapper) {
  background: rgba(0, 0, 0, 0.3);
  border: 1px solid rgba(0, 212, 255, 0.3);
  box-shadow: none;
}

:deep(.el-select .el-input__inner) {
  color: var(--tech-cyan);
}

:deep(.el-select-dropdown) {
  background: rgba(13, 31, 53, 0.95);
  border: 1px solid rgba(0, 212, 255, 0.3);
}

:deep(.el-select-dropdown__item) {
  color: var(--tech-text-secondary);
}

:deep(.el-select-dropdown__item:hover,
.el-select-dropdown__item.selected) {
  background: rgba(0, 212, 255, 0.1);
  color: var(--tech-cyan);
}
</style>
