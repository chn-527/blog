+++
date = '2026-12-12T08:02:46+08:00'
draft = false
title = '用 Shell 写一个服务守护脚本：循环检测与自动拉起'
+++



## 问题

Nginx 偶尔会因为配置错误或内存不足退出。要求是：每 2 秒检测一次状态，发现挂了就自动拉起；
如果连续三次都拉不起来，说明不是偶发问题，脚本自己退出，把情况交给上层的监控或运维处理，而不是无脑重试把日志刷满。

## 判断服务状态用退出码

```bash
check_service(){
    systemctl is-active --quiet "${SERVICE_NAME}"
}
```

`systemctl is-active` 会输出 `active` 或 `inactive`，加上 `--quiet` 之后不打印，只用退出码表示结果：0 表示在运行，非 0 表示没在运行。
这正好可以直接放进 `if`判断，不用去比较字符串。

## 主循环

```bash
while true
do
    if check_service; then
        echo "[$(date '+%F %T')] ${SERVICE_NAME} 运行正常"
        sleep "${CHECK_INTERVAL}"
        continue
    fi

    systemctl start "${SERVICE_NAME}"
    sleep "${CHECK_INTERVAL}"

    if check_service; then
        fail_count=0
    else
        fail_count=$((fail_count + 1))
        if [ "${fail_count}" -ge "${MAX_FAIL_COUNT}" ]; then
            exit 1
        fi
    fi

    sleep "${CHECK_INTERVAL}"
done
```

拉起之后必须等一两秒再复查，因为 `systemctl start` 返回成功只代表命令发出去了，服务真正起来还需要一点时间。立刻判断会误判成失败。

## 踩过的坑

最初写的是这一行：

```bash
fail_count=${fail_count+1}
```

看起来像自增，实际不是。这是**参数展开**的语法，意思是"如果 fail_count 有值，就替换成 1"，所以不管 `fail_count` 之前是多少，这一行的结果永远是 `1`。

后果是计数器永远停在 1，永远到不了 `MAX_FAIL_COUNT`，脚本从"连续失败三次就退出"退化成了"无限重试"。

正确写法二选一：

```bash
fail_count=$((fail_count + 1))
((fail_count++))
```
 `$(( ))` 才是算术展开。

## 既然 systemd 能重启，为什么还要写

如果目标只是"挂了自动起"，`systemd` 的 `Restart=always` 一行配置就够了。写这个脚本有三个实际理由：

1. **容器环境没有 systemd。** Docker 容器里通常只有一个 PID 1，`systemctl` 根本不可用，守护得靠自己。
2. **需要自定义策略。** "连续失败 N 次就停下并告警"这种逻辑，systemd 的 `StartLimitBurst` 能做，但脚本里改起来更直接，也方便接自己的告警命令。
3. **练基本功。** 循环、函数、退出码、时间格式化，这四样是写运维脚本的骨架。

## 用法

[下载脚本](/files/circulation-listen.sh)

```bash

# 查看是否在跑
ps -ef | grep circulation-listen | grep -v grep
```

## 注意事项

- **循环里必须有 `sleep`。** 死循环不带休眠会吃满一个 CPU 核。
- **日志要带时间戳。** 只写"nginx 未运行"，出事后根本不知道是几点发生的。
