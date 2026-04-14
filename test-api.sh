#!/bin/bash

BASE_URL="http://localhost:10013/api/attendance"

echo "========== 班级考勤系统功能测试 =========="
echo ""

echo "=== 测试1: 获取学生列表 ==="
curl -s "$BASE_URL/students"
echo ""
echo ""

echo "=== 测试2: 正常打卡 (S001) ==="
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S001"}'
echo ""
echo ""

echo "=== 测试3: 重复打卡测试 (S001) - 应该失败 ==="
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S001"}'
echo ""
echo ""

echo "=== 测试4: 打卡另一个学生 (S002) ==="
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S002"}'
echo ""
echo ""

echo "=== 测试5: 查询考勤记录 ==="
curl -s "$BASE_URL/records"
echo ""
echo ""

echo "=== 测试6: 按日期查询考勤记录 ==="
TODAY=$(date +%Y-%m-%d)
curl -s "$BASE_URL/records?date=$TODAY"
echo ""
echo ""

echo "=== 测试7: 按学生ID查询考勤记录 ==="
curl -s "$BASE_URL/records?studentId=S001"
echo ""
echo ""

echo "=== 测试8: 出勤统计 ==="
curl -s "$BASE_URL/statistics"
echo ""
echo ""

echo "=== 测试9: 添加新学生 ==="
curl -s -X POST "$BASE_URL/students" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S006","studentName":"测试学生","className":"测试班级"}'
echo ""
echo ""

echo "=== 测试10: 打卡不存在的学生 - 应该失败 ==="
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S999"}'
echo ""
echo ""

echo "=== 测试11: 空学号打卡 - 应该失败 ==="
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":""}'
echo ""
echo ""

echo "=== 测试12: 404接口测试 ==="
curl -s -w "\nHTTP状态码: %{http_code}\n" "$BASE_URL/not-exist"
echo ""

echo "=== 测试13: 405方法测试 ==="
curl -s -w "\nHTTP状态码: %{http_code}\n" -X DELETE "$BASE_URL/students"
echo ""

echo "========== 测试完成 =========="
