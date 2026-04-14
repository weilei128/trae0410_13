import request from '../utils/request'

export function getStudents() {
  return request.get('/attendance/students')
}

export function addStudent(data) {
  return request.post('/attendance/students', data)
}

export function checkIn(studentId) {
  return request.post('/attendance/check-in', { studentId })
}

export function getRecords(params) {
  return request.get('/attendance/records', { params })
}

export function getStatistics(params) {
  return request.get('/attendance/statistics', { params })
}

export function getExportUrl(params) {
  const query = new URLSearchParams()
  if (params.date) query.append('date', params.date)
  if (params.studentId) query.append('studentId', params.studentId)
  return `/api/attendance/export?${query.toString()}`
}
