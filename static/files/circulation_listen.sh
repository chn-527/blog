#!/bin/bash
# Nginx 循环监听守护脚本
# 作用：每隔 2 秒检测一次 nginx 状态；若宕机则尝试启动，连续启动失败则退出脚本

#服务名
SERVICE_NAME=nginx
#检测间隔（秒）
CHECK_INTERVAL=2
#最大失败次数
MAX_FAIL_COUNT=3

check_service(){
    systemctl is-active --quiet "$SERVICE_NAME"
}

while true
do
    # 判断服务石是否已经启动，若未启动先进行启动
    if check_service;then
        echo "[$(date '+%F %T')]检测到${SERVICE_NAME}服务已经启动，正在运行"
        sleep $CHECK_INTERVAL
        continue
    else
        echo "[$(date '+%F %T')]检测到${SERVICE_NAME}服务未启动，正在尝试启动。。。"
        systemctl start ${SERVICE_NAME}
    fi

    sleep $CHECK_INTERVAL    # 等待服务状态稳定之后，进行二次检查
    #判断服务启动是否成功
    if check_service;then
        echo "[$(date '+%F %T')]检测到${SERVICE_NAME}服务成功启动"
        fail_count=0
    else
        fail_count=${fail_count+1}
        echo "[$(date '+%F %T')]${SERVICE_NAME}服务第${fail_count}次启动失败"
        if [ "${fail_count}" -ge "${MAX_FAIL_COUNT}" ];then
            echo "[$(date '+%F %T')]${SERVICE_NAME}服务连续${fail_count}次启动失败，请检查配置"
            exit 1    #表示异常失败
        fi
    fi
    sleep ${CHECK_INTERVAL}
done