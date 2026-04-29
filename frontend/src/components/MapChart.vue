<template>
  <div ref="chartDom" style="width: 100%; height: 500px;"></div>
</template>

<script setup>
import { ref, onMounted, watch, nextTick } from 'vue'
import * as echarts from 'echarts'
import chinaMap from '/public/china.json'

const props = defineProps({
  data: { type: Array, default: () => [] }
})

const chartDom = ref(null)
let myChart = null

const initChart = () => {
  myChart = echarts.init(chartDom.value)
  echarts.registerMap('china', chinaMap)

  const option = {
    tooltip: {
      trigger: 'item',
      formatter: '{b}<br/>数值：{c}'
    },
    visualMap: {
      min: 0,
      max: 100,
      calculable: true,
      inRange: {
        color: ['#e3f7ff', '#80dbff', '#009dff']
      }
    },
    series: [
      {
        type: 'map',
        map: 'china',
        roam: true,
        zoom: 1.2,
        data: props.data
      }
    ]
  }
  myChart.setOption(option)
}

watch(
  () => props.data,
  () => {
    if (myChart) {
      myChart.setOption({
        series: [{ data: props.data }]
      })
    }
  },
  { deep: true }
)

onMounted(() => {
  nextTick(() => initChart())
})
</script>