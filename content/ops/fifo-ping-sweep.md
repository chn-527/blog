+++
date = '2026-12-11T18:35:24+08:00'
draft = false
title = 'FIFO并发扫描'
+++


## 问题

要确认 `192.168.199.0/24` 这个网段里哪些机器在线，用 `ping` 逐个扫。

- **纯串行**：每台等 2 秒超时，254 台要 8 分多钟。
- **无脑并发**：`for i in $(seq 1 254); do ping ... & done`，一瞬间起 254 个进程，机器直接卡死。

## 思路：用命名管道当令牌桶

先造一个"令牌池"，里面放 max_processes个令牌。每个任务开始前必须先取一个令牌，取不到就排队等着；任务结束后把令牌还回去。
这样任何时候最多只有max_processes个任务在跑。

命名管道（FIFO）适合做这个：写入一个字符就相当于放一个令牌，读走一个就相当于拿走一个，读空时 `read` 会自动阻塞，正好实现"排队"。

## 四个关键动作

```bash
mkfifo /tmp/pipe1       # 创建命名管道
exec 6<>/tmp/pipe1      # 用文件描述符 6 持有它

echo "fifo" >&6         # 放令牌
read -u6                # 取令牌，取不到就阻塞
```

`exec 6<>` 这里必须用 `<>` 而不是 `<`。只读方式打开 FIFO 会一直阻塞，直到有进程往里写；用读写方式同时持有两端，open 立刻就返回，不会卡住。

完整结构：

```bash
for i in $(seq 1 ${max_processes}); do echo "fifo" >&6; done   # 放 max_processes个令牌

for i in $(seq 1 254)
do
    read -u6              # 取令牌
    ping_ip "${i}" &      # 起子进程
done
wait
```

主循环里 `read -u6` 每次只放行一个子进程，所以并发数被严格限制在 max_processes个。

## ping 的部分

```bash
ping_ip(){
    local ip="${ip_prefix}.$1"
    if ping -c1 -W2 "${ip}" >/dev/null 2>&1; then
        echo "${ip} 可达"
    else
        echo "${ip} 不可达"
    fi
    echo "fifo" >&6          # 归还令牌
}
```

- `-c1` 只发一个包就结束，不然 ping 会一直跑。
- `-W2` 是等待回应的超时时间，单位秒，决定单台最坏耗时。
- 函数里用 `local` 声明 `ip`，避免和外部变量互相覆盖。
- **归还令牌必须写在函数最后**，否则子进程结束后不还，令牌越用越少，最后所有任务都卡在 `read`。

## 三个坑

**一、第二次运行报 File exists**

`mkfifo` 创建已存在的管道会失败。加一层判断：

```bash
[ -p "${pipe_path}" ] || mkfifo "${pipe_path}"
```

`-p` 专门用来判断"是否为命名管道"。

**二、结束时没 `wait` 就删管道**

```bash
wait
rm -f "${pipe_path}"
```

不加 `wait`，主脚本会立刻执行到 `rm`，而子进程还在往管道里写，全部报错。`wait` 的作用是等所有后台任务结束。

**三、并发数不是越大越好**

10 个 ping 和一个 ping，对目标网段来说差别不大；但如果换成 SSH 探测或者 curl，并发太高会被对端限流甚至封 IP。真实环境里这个数字要按目标承受能力调。


## 用法

[下载脚本](/files/fifo.sh)

```bash
bash fifo-ping-sweep.sh        # 默认并发 10
bash fifo-ping-sweep.sh 30     # 指定并发 30
```

扫描前先把脚本里的 `ip_prefix` 改成自己实际的网段。