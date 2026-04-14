#!/bin/bash
BASE_URL="http://localhost:18012/api/attendance"

echo "=========================================="
echo "班级考勤打卡系统 - 功能测试报告"
echo "测试时间: $(date)"
echo "=========================================="

echo ""
echo "【1. 学生列表接口测试】"
echo "GET /api/attendance/students"
curl -s "$BASE_URL/students" | python3 -m json.tool 2>/dev/null || curl -s "$BASE_URL/students"

echo ""
echo ""
echo "【2. 打卡接口测试 - 正常打卡】"
echo "POST /api/attendance/check-in (studentId: S001)"
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S001"}' | python3 -m json.tool 2>/dev/null || \
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S001"}'

echo ""
echo ""
echo "【3. 重复打卡测试 - 应该返回错误】"
echo "POST /api/attendance/check-in (studentId: S001 - 重复打卡)"
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S001"}' | python3 -m json.tool 2>/dev/null || \
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S001"}'

echo ""
echo ""
echo "【4. 表单校验测试 - 空学号】"
echo "POST /api/attendance/check-in (studentId: 空)"
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":""}' | python3 -m json.tool 2>/dev/null || \
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":""}'

echo ""
echo ""
echo "【5. 表单校验测试 - 不存在的学号】"
echo "POST /api/attendance/check-in (studentId: INVALID)"
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"INVALID"}' | python3 -m json.tool 2>/dev/null || \
curl -s -X POST "$BASE_URL/check-in" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"INVALID"}'

echo ""
echo ""
echo "【6. 考勤记录查询测试】"
echo "GET /api/attendance/records"
curl -s "$BASE_URL/records" | python3 -m json.tool 2>/dev/null || curl -s "$BASE_URL/records"

echo ""
echo ""
echo "【7. 按日期查询测试】"
TODAY=$(date +%Y-%m-%d)
echo "GET /api/attendance/records?date=$TODAY"
curl -s "$BASE_URL/records?date=$TODAY" | python3 -m json.tool 2>/dev/null || curl -s "$BASE_URL/records?date=$TODAY"

echo ""
echo ""
echo "【8. 出勤统计测试】"
echo "GET /api/attendance/statistics"
curl -s "$BASE_URL/statistics" | python3 -m json.tool 2>/dev/null || curl -s "$BASE_URL/statistics"

echo ""
echo ""
echo "【9. 添加学生测试】"
echo "POST /api/attendance/students (新学生)"
curl -s -X POST "$BASE_URL/students" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S006","studentName":"测试学生","className":"计算机1班"}' | python3 -m json.tool 2>/dev/null || \
curl -s -X POST "$BASE_URL/students" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S006","studentName":"测试学生","className":"计算机1班"}'

echo ""
echo ""
echo "【10. 重复添加学生测试】"
echo "POST /api/attendance/students (重复学号)"
curl -s -X POST "$BASE_URL/students" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S006","studentName":"测试学生2","className":"计算机1班"}' | python3 -m json.tool 2>/dev/null || \
curl -s -X POST "$BASE_URL/students" \
  -H "Content-Type: application/json" \
  -d '{"studentId":"S006","studentName":"测试学生2","className":"计算机1班"}'

echo ""
echo ""
echo "【11. 404接口测试】"
echo "GET /api/attendance/not-exist"
curl -s "$BASE_URL/not-exist" | python3 -m json.tool 2>/dev/null || curl -s "$BASE_URL/not-exist"

echo ""
echo ""
echo "【12. 405方法测试 - 使用DELETE请求】"
echo "DELETE /api/attendance/students"
curl -s -X DELETE "$BASE_URL/students" | python3 -m json.tool 2>/dev/null || curl -s -X DELETE "$BASE_URL/students"

echo ""
echo ""
echo "【13. 查询特定学生信息】"
echo "GET /api/attendance/students/S001"
curl -s "$BASE_URL/students/S001" | python3 -m json.tool 2>/dev/null || curl -s "$BASE_URL/students/S001"

echo ""
echo ""
echo "【14. 查询不存在的学生】"
echo "GET /api/attendance/students/NOTEXIST"
curl -s "$BASE_URL/students/NOTEXIST" | python3 -m json.tool 2>/dev/null || curl -s "$BASE_URL/students/NOTEXIST"

echo ""
echo ""
echo "【15. 导出功能测试】"
echo "GET /api/attendance/export (检查响应头)"
curl -s -I "$BASE_URL/export" | head -10

echo ""
echo ""
echo "=========================================="
echo "测试完成"
echo "=========================================="
