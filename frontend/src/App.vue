<template>
  <div class="app-container">
    <el-card class="header-card">
      <h1>班级学生考勤打卡系统</h1>
      <p class="current-time">当前时间: {{ currentTime }}</p>
    </el-card>

    <el-tabs v-model="activeTab" class="main-tabs">
      <el-tab-pane label="学生打卡" name="checkIn">
        <el-card>
          <el-form :model="checkInForm" :rules="checkInRules" ref="checkInFormRef" label-width="100px">
            <el-form-item label="选择学生" prop="studentId">
              <el-select v-model="checkInForm.studentId" placeholder="请选择学生" style="width: 100%">
                <el-option
                  v-for="student in students"
                  :key="student.studentId"
                  :label="`${student.studentId} - ${student.studentName} (${student.className})`"
                  :value="student.studentId"
                />
              </el-select>
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="handleCheckIn" :loading="checkInLoading">
                立即打卡
              </el-button>
              <el-button @click="resetCheckInForm">重置</el-button>
            </el-form-item>
          </el-form>

          <el-divider />

          <div v-if="lastCheckIn" class="check-in-result">
            <h3>打卡成功!</h3>
            <p><strong>学号:</strong> {{ lastCheckIn.studentId }}</p>
            <p><strong>姓名:</strong> {{ lastCheckIn.studentName }}</p>
            <p><strong>班级:</strong> {{ lastCheckIn.className }}</p>
            <p><strong>打卡时间:</strong> {{ formatDateTime(lastCheckIn.checkInTime) }}</p>
            <p>
              <strong>状态:</strong>
              <el-tag :type="lastCheckIn.status === '正常' ? 'success' : 'warning'">
                {{ lastCheckIn.status }}
              </el-tag>
            </p>
          </div>
        </el-card>
      </el-tab-pane>

      <el-tab-pane label="考勤记录" name="records">
        <el-card>
          <el-form :inline="true" :model="queryForm" class="query-form">
            <el-form-item label="日期">
              <el-date-picker
                v-model="queryForm.date"
                type="date"
                placeholder="选择日期"
                format="YYYY-MM-DD"
                value-format="YYYY-MM-DD"
              />
            </el-form-item>
            <el-form-item label="学生">
              <el-select v-model="queryForm.studentId" placeholder="全部学生" clearable style="width: 200px">
                <el-option
                  v-for="student in students"
                  :key="student.studentId"
                  :label="student.studentName"
                  :value="student.studentId"
                />
              </el-select>
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="loadRecords">查询</el-button>
              <el-button @click="resetQuery">重置</el-button>
              <el-button type="success" @click="exportRecords">
                <el-icon><Download /></el-icon> 导出
              </el-button>
            </el-form-item>
          </el-form>

          <el-table :data="records" border stripe v-loading="recordsLoading">
            <el-table-column prop="studentId" label="学号" width="120" />
            <el-table-column prop="studentName" label="姓名" width="120" />
            <el-table-column prop="className" label="班级" width="150" />
            <el-table-column prop="date" label="日期" width="120" />
            <el-table-column label="打卡时间" width="180">
              <template #default="{ row }">
                {{ formatDateTime(row.checkInTime) }}
              </template>
            </el-table-column>
            <el-table-column prop="status" label="状态" width="100">
              <template #default="{ row }">
                <el-tag :type="row.status === '正常' ? 'success' : 'warning'">
                  {{ row.status }}
                </el-tag>
              </template>
            </el-table-column>
          </el-table>
        </el-card>
      </el-tab-pane>

      <el-tab-pane label="出勤统计" name="statistics">
        <el-card>
          <el-form :inline="true" :model="statsForm" class="query-form">
            <el-form-item label="学生">
              <el-select v-model="statsForm.studentId" placeholder="全部学生" clearable style="width: 200px">
                <el-option
                  v-for="student in students"
                  :key="student.studentId"
                  :label="student.studentName"
                  :value="student.studentId"
                />
              </el-select>
            </el-form-item>
            <el-form-item label="开始日期">
              <el-date-picker
                v-model="statsForm.startDate"
                type="date"
                placeholder="选择日期"
                format="YYYY-MM-DD"
                value-format="YYYY-MM-DD"
              />
            </el-form-item>
            <el-form-item label="结束日期">
              <el-date-picker
                v-model="statsForm.endDate"
                type="date"
                placeholder="选择日期"
                format="YYYY-MM-DD"
                value-format="YYYY-MM-DD"
              />
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="loadStatistics">统计</el-button>
            </el-form-item>
          </el-form>

          <el-row :gutter="20" v-if="statistics">
            <el-col :span="6">
              <el-statistic title="考勤天数" :value="statistics.totalDays" />
            </el-col>
            <el-col :span="6">
              <el-statistic title="正常打卡" :value="statistics.normalCount" />
            </el-col>
            <el-col :span="6">
              <el-statistic title="迟到次数" :value="statistics.lateCount" />
            </el-col>
            <el-col :span="6">
              <el-statistic title="出勤率" :value="statistics.attendanceRate" />
            </el-col>
          </el-row>
        </el-card>
      </el-tab-pane>

      <el-tab-pane label="学生管理" name="students">
        <el-card>
          <el-form :model="studentForm" :rules="studentRules" ref="studentFormRef" :inline="true" class="add-form">
            <el-form-item label="学号" prop="studentId">
              <el-input v-model="studentForm.studentId" placeholder="请输入学号" />
            </el-form-item>
            <el-form-item label="姓名" prop="studentName">
              <el-input v-model="studentForm.studentName" placeholder="请输入姓名" />
            </el-form-item>
            <el-form-item label="班级" prop="className">
              <el-input v-model="studentForm.className" placeholder="请输入班级" />
            </el-form-item>
            <el-form-item>
              <el-button type="primary" @click="handleAddStudent">添加学生</el-button>
            </el-form-item>
          </el-form>

          <el-table :data="students" border stripe>
            <el-table-column prop="studentId" label="学号" width="150" />
            <el-table-column prop="studentName" label="姓名" width="150" />
            <el-table-column prop="className" label="班级" />
          </el-table>
        </el-card>
      </el-tab-pane>
    </el-tabs>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, onUnmounted } from 'vue'
import { ElMessage } from 'element-plus'
import { Download } from '@element-plus/icons-vue'
import { getStudents, addStudent, checkIn, getRecords, getStatistics, getExportUrl } from './api/attendance'

const activeTab = ref('checkIn')
const students = ref([])
const records = ref([])
const statistics = ref(null)
const currentTime = ref('')
const checkInLoading = ref(false)
const recordsLoading = ref(false)
const lastCheckIn = ref(null)

const checkInFormRef = ref(null)
const studentFormRef = ref(null)

const checkInForm = reactive({
  studentId: ''
})

const checkInRules = {
  studentId: [
    { required: true, message: '请选择学生', trigger: 'change' }
  ]
}

const queryForm = reactive({
  date: '',
  studentId: ''
})

const statsForm = reactive({
  studentId: '',
  startDate: '',
  endDate: ''
})

const studentForm = reactive({
  studentId: '',
  studentName: '',
  className: ''
})

const studentRules = {
  studentId: [
    { required: true, message: '请输入学号', trigger: 'blur' },
    { min: 1, max: 20, message: '学号长度为1-20个字符', trigger: 'blur' }
  ],
  studentName: [
    { required: true, message: '请输入姓名', trigger: 'blur' },
    { min: 2, max: 20, message: '姓名长度为2-20个字符', trigger: 'blur' }
  ],
  className: [
    { required: true, message: '请输入班级', trigger: 'blur' }
  ]
}

let timeInterval = null

const updateTime = () => {
  const now = new Date()
  currentTime.value = now.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit'
  })
}

const formatDateTime = (dateTime) => {
  if (!dateTime) return ''
  return dateTime.replace('T', ' ')
}

const loadStudents = async () => {
  try {
    const res = await getStudents()
    students.value = res.data || []
  } catch (error) {
    console.error('加载学生列表失败:', error)
  }
}

const handleCheckIn = async () => {
  if (!checkInFormRef.value) return
  
  await checkInFormRef.value.validate(async (valid) => {
    if (!valid) return
    
    checkInLoading.value = true
    try {
      const res = await checkIn(checkInForm.studentId)
      lastCheckIn.value = res.data
      ElMessage.success('打卡成功!')
    } catch (error) {
      console.error('打卡失败:', error)
    } finally {
      checkInLoading.value = false
    }
  })
}

const resetCheckInForm = () => {
  checkInForm.studentId = ''
  lastCheckIn.value = null
  checkInFormRef.value?.resetFields()
}

const loadRecords = async () => {
  recordsLoading.value = true
  try {
    const params = {}
    if (queryForm.date) params.date = queryForm.date
    if (queryForm.studentId) params.studentId = queryForm.studentId
    
    const res = await getRecords(params)
    records.value = res.data || []
  } catch (error) {
    console.error('加载记录失败:', error)
  } finally {
    recordsLoading.value = false
  }
}

const resetQuery = () => {
  queryForm.date = ''
  queryForm.studentId = ''
  loadRecords()
}

const exportRecords = () => {
  const params = {}
  if (queryForm.date) params.date = queryForm.date
  if (queryForm.studentId) params.studentId = queryForm.studentId
  
  const url = getExportUrl(params)
  window.open(url, '_blank')
}

const loadStatistics = async () => {
  try {
    const params = {}
    if (statsForm.studentId) params.studentId = statsForm.studentId
    if (statsForm.startDate) params.startDate = statsForm.startDate
    if (statsForm.endDate) params.endDate = statsForm.endDate
    
    const res = await getStatistics(params)
    statistics.value = res.data
  } catch (error) {
    console.error('加载统计失败:', error)
  }
}

const handleAddStudent = async () => {
  if (!studentFormRef.value) return
  
  await studentFormRef.value.validate(async (valid) => {
    if (!valid) return
    
    try {
      await addStudent({
        studentId: studentForm.studentId,
        studentName: studentForm.studentName,
        className: studentForm.className
      })
      ElMessage.success('添加学生成功!')
      studentForm.studentId = ''
      studentForm.studentName = ''
      studentForm.className = ''
      studentFormRef.value.resetFields()
      loadStudents()
    } catch (error) {
      console.error('添加学生失败:', error)
    }
  })
}

onMounted(() => {
  updateTime()
  timeInterval = setInterval(updateTime, 1000)
  loadStudents()
  loadRecords()
  loadStatistics()
})

onUnmounted(() => {
  if (timeInterval) {
    clearInterval(timeInterval)
  }
})
</script>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: 'Helvetica Neue', Helvetica, 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', Arial, sans-serif;
  background-color: #f5f7fa;
}

.app-container {
  max-width: 1200px;
  margin: 20px auto;
  padding: 0 20px;
}

.header-card {
  text-align: center;
  margin-bottom: 20px;
}

.header-card h1 {
  color: #409eff;
  margin-bottom: 10px;
}

.current-time {
  color: #909399;
  font-size: 14px;
}

.main-tabs {
  background: #fff;
  padding: 20px;
  border-radius: 4px;
}

.query-form {
  margin-bottom: 20px;
}

.add-form {
  margin-bottom: 20px;
  padding: 20px;
  background: #f5f7fa;
  border-radius: 4px;
}

.check-in-result {
  padding: 20px;
  background: #f0f9eb;
  border-radius: 4px;
  border: 1px solid #e1f3d8;
}

.check-in-result h3 {
  color: #67c23a;
  margin-bottom: 15px;
}

.check-in-result p {
  margin: 8px 0;
  color: #606266;
}
</style>
