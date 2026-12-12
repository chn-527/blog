+++
date = '2026-12-12T08:15:50+08:00'
draft = false
title = '日志按时间批次压缩归档：一个双循环 Shell 脚本'
+++



## 问题

多台机器持续产生访问日志，文件名格式为 `IP_时分秒.access.log`，例如 `192.168.199.11_121036.access.log`。同一秒生成的属于同一批次
要求：

- 同一批次的文件打成一个压缩包 `log_compress_121036.tar.gz`
- **压缩成功后才删除原文件**，压缩失败必须保留
- 全程不需要人工干预

## 思路

脚本里跑两个死循环，互不干扰：

```bash
produce_log_files &      # 生产端：每 10 秒造一批文件
compress_log_files &     # 压缩端：每秒扫一次，压最新批次
wait
```

生产端每轮随机取 2 到 8 个 IP，用当前时分秒做后缀 `touch` 出空文件，模拟真实日志。

```bash
let "ip_count=RANDOM % 7 +2"      # 2-8 之间
now_time=$(date "+%H%M%S")
```

压缩端负责发现新批次、打包、清理。

## 怎么找到"最新批次"


```bash
compress_time=$(find . -name "*.access.log" -exec basename {} \; \
    | awk -F_ '{print $2}' | awk -F. '{print $1}' \
    | sort -r | uniq | awk 'NR==1{print}')
```

拆开看每一步：

| 步骤 | 输出 |
|---|---|
| `find -name "*.access.log"` | 拿到所有文件名 |
| `basename {}` | 去掉路径，只剩 `IP_时间戳.access.log` |
| `awk -F_ '{print $2}'` | 按 `_` 切，取第 2 段，即时间戳 |
| `awk -F. '{print $1}'` | 去掉 `.access.log` 后缀 |
| `sort -r` | 降序排序 |
| `uniq` | 去重（同一批次有多个文件） |
| `awk 'NR==1'` | 取第一行，也就是最大时间戳 |


## 压缩成功才删

```bash
if find . -name "*${compress_time}.access.log" -print0 \
    | xargs -0 -r tar -czPf "log_compress_${compress_time}.tar.gz"
then
    find . -name "*${compress_time}.access.log" -exec rm -f {} \;
else
    echo "压缩失败，保留原文件"
fi
```

几个细节：

- `-print0` 配合 `xargs -0`，文件名里带空格或特殊字符也不会被截断。
- `xargs -r` 表示"没有输入就不执行命令"，避免空参数时 tar 报错。
- `if` 判断的是整条管道的退出码，tar 失败就进 else 分支，**绝不删源文件**。

## 注意事项

**生产和压缩存在竞态**

压缩端每秒扫一次，可能在某个批次还在生成时就把它打包了，剩下的几个文件变成下一批，导致批次被拆散。

这个脚本用"只处理已出现的最大时间戳"来缓解：新批次刚出现时，压缩端处理的往往还是上一批，等这一批写完了才轮到它。更严谨的做法是加一个"批次完成标记"文件，或者约定只压缩 30 秒以前的批次。

## 用法

[下载脚本](/files/press_logs.sh)

```bash
mkdir -p /tmp/logtest && cd /tmp/logtest
bash press-logs.sh
```

跑一会儿就能看到目录里不断出现 `*.access.log`，随后被压成 `log_compress_*.tar.gz`，同时 `compress.log` 里记录了每一次生成、压缩成功与失败。

## 总结

1. **按批次归并**：用文件名里的时间戳做分组键，而不是靠修改时间。
2. **先成功再删除**：所有清理动作都放在"上一步确实成功"之后。
3. **两个循环解耦合**：生产和消费各跑各的，互不阻塞。
