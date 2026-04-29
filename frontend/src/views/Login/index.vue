<template>
  <div class="login-wrapper">
    <div class="login-container tech-card">
      <div class="corner top-left"></div>
      <div class="corner top-right"></div>
      <div class="corner bottom-left"></div>
      <div class="corner bottom-right"></div>
      
      <div class="login-header">
        <el-icon :size="48"><UserFilled /></el-icon>
        <h2>用户登录</h2>
        <div class="subtitle">医疗资源公平性与可及性分析平台</div>
      </div>
      
      <form @submit.prevent="handleLogin" class="login-form">
        <div class="form-group">
          <label>用户名</label>
          <el-input 
            v-model="loginForm.username" 
            placeholder="请输入用户名"
            size="large"
            class="tech-input"
          >
            <template #prefix>
              <el-icon><User /></el-icon>
            </template>
          </el-input>
        </div>
        
        <div class="form-group">
          <label>密码</label>
          <el-input 
            v-model="loginForm.password" 
            type="password"
            placeholder="请输入密码"
            size="large"
            class="tech-input"
            show-password
          >
            <template #prefix>
              <el-icon><Lock /></el-icon>
            </template>
          </el-input>
        </div>
        
        <div class="form-group">
          <label>角色选择</label>
          <el-radio-group v-model="loginForm.role" class="role-group">
            <el-radio-button value="user" size="large">
              <el-icon><User /></el-icon>
              普通用户
            </el-radio-button>
            <el-radio-button value="admin" size="large">
              <el-icon><Avatar /></el-icon>
              管理员
            </el-radio-button>
          </el-radio-group>
        </div>
        
        <el-button type="primary" native-type="submit" size="large" class="login-btn">
          登录
        </el-button>
      </form>
      
      <div class="login-footer">
        <span>默认账号: user / admin</span>
        <span>密码: password</span>
        <span>时间: 2026.4</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { reactive } from 'vue'
import { useRouter } from 'vue-router'
import { User, Lock, UserFilled, Avatar } from '@element-plus/icons-vue'

const router = useRouter()

const loginForm = reactive({
  username: '',
  password: '',
  role: 'user'
})

const handleLogin = () => {
  console.log('登录信息:', loginForm)
  router.push('/dashboard')
}
</script>

<style scoped>
@import '@/styles/tech-theme.css';

.login-wrapper {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: var(--tech-bg-primary);
}

.login-container {
  width: 420px;
  padding: 40px;
  position: relative;
  background: rgba(13, 31, 53, 0.95);
  border: 1px solid rgba(0, 212, 255, 0.3);
  border-radius: 12px;
}

.login-header {
  text-align: center;
  margin-bottom: 30px;
}

.login-header .el-icon {
  color: var(--tech-cyan);
  margin-bottom: 15px;
}

.login-header h2 {
  font-size: 28px;
  color: var(--tech-cyan);
  margin: 0 0 10px 0;
}

.login-header .subtitle {
  font-size: 14px;
  color: var(--tech-text-muted);
}

.login-form {
  margin-bottom: 20px;
}

.form-group {
  margin-bottom: 20px;
}

.form-group label {
  display: block;
  margin-bottom: 8px;
  color: var(--tech-cyan);
  font-size: 14px;
}

.role-group {
  display: flex;
  gap: 10px;
  width: 100%;
}

.role-group :deep(.el-radio-button) {
  flex: 1;
}

.role-group :deep(.el-radio-button__inner) {
  width: 100%;
  background: rgba(0, 0, 0, 0.3);
  border: 1px solid rgba(0, 212, 255, 0.3);
  color: var(--tech-text-secondary);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

.role-group :deep(.el-radio-button__original-radio:checked + .el-radio-button__inner) {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(0, 119, 255, 0.3));
  border-color: var(--tech-cyan);
  color: var(--tech-cyan);
  box-shadow: 0 0 15px rgba(0, 212, 255, 0.4);
}

.login-btn {
  width: 100%;
  height: 44px;
  font-size: 16px;
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.3), rgba(0, 119, 255, 0.3));
  border: 1px solid var(--tech-cyan);
  color: var(--tech-cyan);
}

.login-btn:hover {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.5), rgba(0, 119, 255, 0.5));
  box-shadow: 0 0 20px rgba(0, 212, 255, 0.5);
}

.login-footer {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  color: var(--tech-text-muted);
  padding-top: 15px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

:deep(.tech-input .el-input__wrapper) {
  background: rgba(0, 0, 0, 0.3);
  border: 1px solid rgba(0, 212, 255, 0.3);
  box-shadow: none;
}

:deep(.tech-input .el-input__inner) {
  color: #fff;
}
</style>