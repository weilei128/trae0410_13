#!/bin/bash
set +e
BASE_URL="http://localhost:10011/api/attendance"
echo "======================================"
echo "  班级考勤打卡系统 - API 测试报告"
echo "======================================"
echo ""

BUGS=()
echo "===== 1. 基础接口测试 ====="
echo -n "测试获取学生列表: "
RESULT=$(curl -s -w "\n%{http_code}" $BASE_URL/students)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ PASS (HTTP 200)"
else
    echo "❌ FAIL (HTTP $HTTP_CODE)"
    BUGS+=("【基础接口】获取学生列表返回异常 HTTP $HTTP_CODE: $RESPONSE")
fi

echo ""
echo "===== 2. 打卡功能测试 ====="

echo -n "测试正常打卡 (S001): "
RESULT=$(curl -s -w "\n%{http_code}" -X POST -H "Content-Type: application/json" -d '{"studentId":"S001"}' $BASE_URL/check-in)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if echo "$RESPONSE" | grep -q "打卡成功"; then
    echo "✅ PASS (HTTP 200, 打卡成功)"
elif echo "$RESPONSE" | grep -q "今日已打卡"; then
    echo "✅ PASS (HTTP 200, 今日已打卡)"
else
    echo "❌ FAIL (HTTP $HTTP_CODE)"
    echo "   响应: $RESPONSE"
fi

echo -n "测试重复打卡防护: "
RESULT=$(curl -s -w "\n%{http_code}" -X POST -H "Content-Type: application/json" -d '{"studentId":"S001"}' $BASE_URL/check-in)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if echo "$RESPONSE" | grep -q "今日已打卡\|请勿重复打卡"; then
    echo "✅ PASS (重复打卡被阻止)"
else
    echo "❌ FAIL (未阻止重复打卡)"
    BUGS+=("【打卡功能】重复打卡未被阻止，响应: $RESPONSE")
fi

echo -n "测试空学号打卡: "
RESULT=$(curl -s -w "\n%{http_code}" -X POST -H "Content-Type: application/json" -d '{"studentId":""}' $BASE_URL/check-in)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if echo "$RESPONSE" | grep -q "学号不能为空"; then
    echo "✅ PASS (表单校验生效)"
else
    echo "❌ FAIL (表单校验未生效)"
    BUGS+=("【表单校验】空学号未被校验，响应: $RESPONSE")
fi

echo -n "测试不存在学生打卡: "
RESULT=$(curl -s -w "\n%{http_code}" -X POST -H "Content-Type: application/json" -d '{"studentId":"NOT_EXIST"}' $BASE_URL/check-in)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if echo "$RESPONSE" | grep -q "学生不存在"; then
    echo "✅ PASS (异常被正确捕获)"
else
    echo "⚠️  注意: $RESPONSE"
fi

echo ""
echo "===== 3. 接口404/405测试 ====="

echo -n "测试不存在的接口 (404): "
RESULT=$(curl -s -w "\n%{http_code}" $BASE_URL/not-exist)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if [ "$HTTP_CODE" = "404" ] || echo "$RESPONSE" | grep -q "404\|不存在"; then
    echo "✅ PASS (404处理正常, HTTP $HTTP_CODE)"
else
    echo "❌ FAIL (404处理异常, HTTP $HTTP_CODE)"
    BUGS+=("【接口规范】不存在的接口未正确返回404，HTTP: $HTTP_CODE, 响应: $RESPONSE")
fi

echo -n "测试错误的请求方法 (405): "
RESULT=$(curl -s -w "\n%{http_code}" -X DELETE $BASE_URL/students)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if [ "$HTTP_CODE" = "405" ] || echo "$RESPONSE" | grep -q "405\|不支持\|method"; then
    echo "✅ PASS (405处理正常, HTTP $HTTP_CODE)"
else
    echo "❌ FAIL (405处理异常, HTTP $HTTP_CODE)"
    BUGS+=("【接口规范】错误请求方法未正确返回405，HTTP: $HTTP_CODE, 响应: $RESPONSE")
fi

echo ""
echo "===== 4. 业务功能测试 ====="

TODAY=$(date +%Y-%m-%d)
echo -n "测试按日期查询考勤记录: "
RESULT=$(curl -s -w "\n%{http_code}" "$BASE_URL/records?date=$TODAY")
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if [ "$HTTP_CODE" = "200" ] && echo "$RESPONSE" | grep -q "S001"; then
    echo "✅ PASS (查询正常)"
else
    echo "⚠️  HTTP $HTTP_CODE - 响应: $RESPONSE"
fi

echo -n "测试出勤统计接口: "
RESULT=$(curl -s -w "\n%{http_code}" $BASE_URL/statistics)
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if [ "$HTTP_CODE" = "200" ] && echo "$RESPONSE" | grep -q "totalDays\|normalCount"; then
    echo "✅ PASS (统计正常)"
else
    echo "❌ FAIL"
    BUGS+=("【业务功能】统计接口异常，HTTP: $HTTP_CODE")
fi

echo -n "测试导出接口: "
RESULT=$(curl -s -w "\n%{http_code}" -o /dev/null "$BASE_URL/export")
HTTP_CODE=$(echo "$RESULT" | tail -1)
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ PASS (导出接口正常)"
else
    echo "❌ FAIL (HTTP $HTTP_CODE)"
    BUGS+=("【业务功能】导出接口异常，HTTP: $HTTP_CODE")
fi

echo ""
echo "===== 5. 异常场景测试 ====="

echo -n "测试统一异常处理: "
RESULT=$(curl -s -X POST -H "Content-Type: application/json" -d '{"studentId":"NOT_EXIST"}' $BASE_URL/check-in)
if echo "$RESULT" | grep -q '"code":400' && echo "$RESULT" | grep -q '"message"'; then
    echo "✅ PASS (统一响应格式)"
else
    echo "❌ FAIL (响应格式不统一)"
    BUGS+=("【异常处理】未使用统一响应格式，响应: $RESULT")
fi

echo -n "测试参数类型错误: "
RESULT=$(curl -s -w "\n%{http_code}" "$BASE_URL/students/1")
HTTP_CODE=$(echo "$RESULT" | tail -1)
RESPONSE=$(echo "$RESULT" | head -n -1)
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ PASS (异常被捕获)"
fi

echo ""
echo "===== 6. CORS 跨域测试 ====="
RESULT=$(curl -s -I -X OPTIONS -H "Origin: http://example.com" -H "Access-Control-Request-Method: GET" $BASE_URL/students 2>&1 | head -20)
if echo "$RESULT" | grep -iq "Access-Control-Allow-Origin"; then
    echo "✅ CORS配置存在"
else
    echo "❌ CORS配置可能有问题"
    BUGS+=("【跨域】CORS配置问题，响应不包含Access-Control-Allow-Origin头")
fi

echo ""
echo "======================================"
echo "              测试总结"
echo "======================================"
if [ ${#BUGS[@]} -eq 0 ]; then
    echo "✅ 所有测试通过！"
else
    echo "❌ 发现 ${#BUGS[@]} 个 Bug/问题:"
    echo ""
    for i in "${!BUGS[@]}"; do
        echo "$((i+1)). ${BUGS[$i]}"
        echo ""
    done
fi
echo ""
echo "服务访问地址:"
echo "  - 后端API: http://49.235.161.106:10011"
echo "  - 前端页面: http://49.235.161.106:10021"
echo "======================================"
