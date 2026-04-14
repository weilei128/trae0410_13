#!/bin/bash

BASE_URL="http://localhost:10013/api/attendance"

echo "========== 更多测试场景 =========="
echo ""

echo "=== 测试14: 导出考勤记录 (无参数) ==="
curl -s -o /tmp/export-all.xlsx -w "导出文件大小: %{size_download} bytes\nHTTP状态码: %{http_code}\n" "$BASE_URL/export"
echo ""

echo "=== 测试15: 按日期导出考勤记录 ==="
TODAY=$(date +%Y-%m-%d)
curl -s -o /tmp/export-today.xlsx -w "导出文件大小: %{size_download} bytes\nHTTP状态码: %{http_code}\n" "$BASE_URL/export?date=$TODAY"
echo ""

echo "=== 测试16: 按学生导出考勤记录 ==="
curl -s -o /tmp/export-s001.xlsx -w "导出文件大小: %{size_download} bytes\nHTTP状态码: %{http_code}\n" "$BASE_URL/export?studentId=S001"
echo ""

echo "=== 测试17: 统计 - 指定学生 ==="
curl -s "$BASE_URL/statistics?studentId=S001"
echo ""
echo ""

echo "=== 测试18: 统计 - 指定日期范围 ==="
curl -s "$BASE_URL/statistics?startDate=2026-04-01&endDate=2026-04-30"
echo ""
echo ""

echo "=== 测试19: 查询不存在的日期 ==="
curl -s "$BASE_URL/records?date=2025-01-01"
echo ""
echo ""

echo "=== 测试20: 查询不存在的学生 ==="
curl -s "$BASE_URL/records?studentId=S999"
echo ""
echo ""

echo "=== 测试21: 添加重复学生ID ==="
curl -s -X POST "$BASE_URL/students" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S001","studentName":"重复学生","className":"测试班级"}'
echo ""
echo ""

echo "=== 测试22: 添加学生 - 缺少字段 ==="
curl -s -X POST "$BASE_URL/students" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S007"}'
echo ""
echo ""

echo "=== 测试23: 打卡 - 空JSON ==="
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{}'
echo ""
echo ""

echo "=== 测试24: 打卡 - 错误Content-Type ==="
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: text/plain" \
  -d '{"studentId":"S001"}'
echo ""
echo ""

echo "=== 测试25: 前端页面访问测试 ==="
curl -s -o /dev/null -w "HTTP状态码: %{http_code}\n" "http://localhost:10023/"
echo ""

echo "=== 测试26: API代理测试 ==="
curl -s "http://localhost:10023/api/attendance/students"
echo ""
echo ""

echo "========== 测试完成 =========="
