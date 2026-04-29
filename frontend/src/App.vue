<template>
  <div class="app-container tech-grid-bg">
    <!-- 顶部标题栏 -->
    <header class="tech-header">
      <div class="header-decoration left"></div>
      <div class="header-title">
        <h1>中国医疗公平性与可及性分析平台</h1>
        <div class="header-subtitle">Medical Equity and Accessibility Analysis Platform</div>
      </div>
<div class="header-decoration right"></div>
       
       <div class="header-controls">
         <div class="profile-btn" @click="goProfile">
           <el-icon><User /></el-icon>
           <span>个人中心</span>
         </div>
         <div class="login-btn" @click="goLogin">
           <span>登录</span>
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
import { 
  DataLine, Search, MapLocation, TrendCharts, 
  ScaleToOriginal, Location, User
} from '@element-plus/icons-vue'



const menuItems = [
  { path: '/dashboard', name: '资源面板', icon: DataLine },
  { path: '/data-query', name: '数据查询', icon: Search },
  { path: '/spatial', name: '时空分析', icon: TrendCharts },
  { path: '/equity', name: '公平评估', icon: ScaleToOriginal },
  { path: '/accessibility', name: '可及性分析', icon: Location }
]

const goProfile = () => {
  window.location.href = '/profile'
}

const goLogin = () => {
  window.location.href = '/login'
}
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
  gap: 15px;
  align-items: center;
}

.profile-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 16px;
  background: rgba(0, 212, 255, 0.1);
  border: 1px solid rgba(0, 212, 255, 0.3);
  border-radius: 6px;
  color: var(--tech-cyan);
  cursor: pointer;
  transition: all 0.3s ease;
}

.profile-btn:hover {
  background: rgba(0, 212, 255, 0.2);
  box-shadow: 0 0 10px rgba(0, 212, 255, 0.3);
}

.login-btn {
  padding: 8px 20px;
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.2), rgba(0, 119, 255, 0.2));
  border: 1px solid var(--tech-cyan);
  border-radius: 6px;
  color: var(--tech-cyan);
  cursor: pointer;
  transition: all 0.3s ease;
}

.login-btn:hover {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.4), rgba(0, 119, 255, 0.4));
  box-shadow: 0 0 15px rgba(0, 212, 255, 0.4);
}

.user-info {
  cursor: pointer;
}

.user-dropdown {
  display: flex;
  align-items: center;
  gap: 8px;
  color: var(--tech-cyan);
  padding: 8px 15px;
  background: rgba(0, 212, 255, 0.1);
  border: 1px solid rgba(0, 212, 255, 0.3);
  border-radius: 6px;
}

:deep(.el-dropdown-menu) {
  background: rgba(13, 31, 53, 0.95);
  border: 1px solid rgba(0, 212, 255, 0.3);
}

:deep(.el-dropdown-menu__item) {
  color: var(--tech-text-secondary);
}

:deep(.el-dropdown-menu__item:hover) {
  background: rgba(0, 212, 255, 0.1);
  color: var(--tech-cyan);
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
  gap: 8px;
  padding: 12px 28px;
  color: var(--tech-text-secondary);
  text-decoration: none;
  border-radius: 6px;
  transition: all 0.3s ease;
  border: 1px solid transparent;
  font-size: 15px;
  font-weight: 500;
}

.nav-item:hover {
  background: rgba(0, 212, 255, 0.15);
  color: var(--tech-cyan);
  border-color: rgba(0, 212, 255, 0.4);
  transform: translateY(-1px);
}

.nav-item.active {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.25), rgba(0, 119, 255, 0.25));
  color: var(--tech-cyan);
  border-color: var(--tech-cyan);
  box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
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
<template>
  <div class="app-container">

    <nav class="nav-bar">
      <router-link to="/dashboard" class="nav-item">资源面板</router-link>
      <router-link to="/data-query" class="nav-item">数据查询</router-link>
      <router-link to="/spacetime-evolution" class="nav-item">时空演化</router-link>
      <router-link to="/accessibility-analysis" class="nav-item">可及性分析</router-link>
      <router-link to="/fairness-analysis" class="nav-item">公平性分析</router-link>
    </nav>


    <router-view />
  </div>
</template>

<script setup>

</script>

<style scoped>

.nav-bar {
  height: 60px;
  line-height: 60px;
  background: #409eff; 
  display: flex;
  padding: 0 20px;
}
.nav-item {
  color: #fff;
  text-decoration: none;
  margin: 0 15px;
  font-size: 16px;
}
.nav-item.router-link-active {
  font-weight: bold;
  border-bottom: 2px solid #fff;
}
</style>