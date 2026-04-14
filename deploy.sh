#!/bin/bash
set -e

echo "===== 班级考勤打卡系统部署 ====="
APP_DIR="/opt/apps/memo-app-10011"
BACKEND_PORT=10011
FRONTEND_PORT=10021

cd $APP_DIR

echo "===== 1. 清理旧进程 ====="
fuser -k ${BACKEND_PORT}/tcp 2>/dev/null || true
pkill -f "attendance-system-10011" 2>/dev/null || true
sleep 2
echo "端口清理完成"

echo "===== 2. 前端构建 ====="
mkdir -p frontend/src
tar xzf frontend.tar.gz -C frontend/
cd frontend

if command -v npm &> /dev/null; then
    npm install
    npm run build
    echo "前端构建完成"
else
    echo "警告: npm未找到，使用已构建的dist"
    mkdir -p dist
fi

echo "===== 3. 配置Nginx ====="
cat > /etc/nginx/conf.d/attendance-10021.conf << EOF
server {
    listen ${FRONTEND_PORT};
    server_name localhost;
    root ${APP_DIR}/frontend/dist;
    index index.html;

    location / {
        try_files \$uri \$uri/ /index.html;
    }

    location /api {
        proxy_pass http://localhost:${BACKEND_PORT};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
EOF

nginx -t 2>/dev/null && nginx -s reload 2>/dev/null || systemctl restart nginx
echo "Nginx配置完成，端口: ${FRONTEND_PORT}"

echo "===== 4. 启动后端服务 ====="
cd $APP_DIR/backend
nohup java -jar attendance-system-10011.jar \
    --server.port=${BACKEND_PORT} \
    --attendance.data-file=${APP_DIR}/data/attendance-10011.json \
    > ${APP_DIR}/logs/backend-10011.log 2>&1 &
echo $! > ${APP_DIR}/backend/pid.txt

sleep 10
echo "后端服务启动中，PID: $(cat ${APP_DIR}/backend/pid.txt)"

echo "===== 5. 服务状态检查 ====="
netstat -tlnp | grep -E ":(${BACKEND_PORT}|${FRONTEND_PORT})" || true
curl -s http://localhost:${BACKEND_PORT}/api/attendance/students || echo "后端API测试"

echo "===== 部署完成 ====="
echo "前端地址: http://49.235.161.106:${FRONTEND_PORT}"
echo "后端地址: http://49.235.161.106:${BACKEND_PORT}"
echo "日志文件: ${APP_DIR}/logs/backend-10011.log"
