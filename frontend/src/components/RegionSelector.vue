<template>
  <div class="region-selector" style="display: flex; gap: 12px; margin-bottom: 16px;">
    <el-select
      v-model="selectedProvince"
      placeholder="选择省份"
      style="width: 180px"
      @change="onProvinceChange"
    >
      <el-option label="全国" value="all" />
      <el-option
        v-for="item in provinceList"
        :key="item.code"
        :label="item.name"
        :value="item.code"
      />
    </el-select>

    <el-select
      v-model="selectedCity"
      placeholder="选择城市"
      style="width: 180px"
      :disabled="selectedProvince === 'all'"
      @change="onCityChange"
    >
      <el-option label="全省" value="all" />
      <el-option
        v-for="item in cityList"
        :key="item.code"
        :label="item.name"
        :value="item.code"
      />
    </el-select>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import chinaMap from '/public/china.json'

const emit = defineEmits(['regionChange'])

const selectedProvince = ref('all')
const selectedCity = ref('all')
const provinceList = ref([])
const cityList = ref([])

onMounted(() => {
  provinceList.value = chinaMap.features.map(item => ({
    code: item.properties.adcode,
    name: item.properties.name
  }))
})

const onProvinceChange = () => {
  selectedCity.value = 'all'
  cityList.value = []
  emitChange()
}

const onCityChange = () => {
  emitChange()
}

const emitChange = () => {
  emit('regionChange', {
    province: selectedProvince.value,
    city: selectedCity.value
  })
}
</script>