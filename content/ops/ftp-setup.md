+++
title = "一键搭建 FTP 服务：从装包到开端口的一条龙脚本"
date = '2026-12-11T18:08:36+08:00'
draft = false
+++


## 为什么要写成脚本

手工配 vsftpd 要做七件事：装包、建用户、设密码、备目录、改配置、写白名单、起服务。中间漏一步就连不上，而且报错信息往往不指向真正的原因
——比如用户明明建了、密码也对，登录仍然 530，实际是 `/sbin/nologin` 没写进 `/etc/shells`。

写成脚本之后，一条命令跑完，配置全部固化下来，重复执行也不会把文件写乱。

## 手工要做的七件事

1. `yum install -y vsftpd`
2. 建系统用户，shell 设为 `/sbin/nologin`
3. 设置密码
4. 准备上传根目录，把属主改给 ftp 用户
5. 改 `/etc/vsftpd/vsftpd.conf`：端口、chroot、白名单、日志
6. 写 `/etc/vsftpd/user_list`，只放行指定用户
7. 启动服务

## 让它能反复执行

写完随手一跑没问题，但第二次、第三次执行时很容易把配置写成重复行，或者把备份文件覆盖成最新版本。所以每个写操作都加了前置判断：

| 动作 | 防重复思路 |
|---|---|
| 建用户 | 先用 `id` 判断，不存在才执行 `useradd` |
| 建目录 | 先用 `-d` 判断，不存在才 `mkdir` |
| 写配置 | 先用 `grep -q` 判断，不在文件里才追加 |
| 备份配置 | 先判断 `_bak` 文件是否已存在，存在就跳过 |

`grep -q` 只返回退出码不打印内容，用它做条件最合适：已经在文件里就什么都不做，不在才追加。

## 三个踩过的坑

**一、nologin 用户被拒绝登录**

为了让 ftp 用户只能传文件、不能登shell，创建时指定了 `-s /sbin/nologin`。但 vsftpd 校验时会检查这个 shell 是否在 `/etc/shells` 里，不在就一律拒绝，日志只写一句 530，看不出原因。

解决：`grep -q "/sbin/nologin" /etc/shells || echo "/sbin/nologin" >> /etc/shells`。

**二、chroot 目录可写时报 500 OOPS**

开启 `chroot_local_user=YES` 把用户锁在根目录里，但根目录如果对该用户可写，vsftpd 出于安全考虑直接拒绝，报 `500 OOPS: vsftpd: refusing to run with writable root inside chroot()`。

解决：加一行 `allow_writeable_chroot=YES`。

**三、`listen` 与 `listen_ipv6` 冲突**

默认配置里 `listen=NO`、`listen_ipv6=YES`，两者同时生效时 vsftpd 可能起不来，或者只监听 IPv6 导致 IPv4 连不上。脚本里把这两行注释掉，让服务按独立模式监听 IPv4。

## 用法

[下载脚本](/files/ftp.sh)

```bash
# 先把 FTP_PASS 改成自己的密码
vim ftp-setup.sh

sudo bash ftp-setup.sh
```

跑完可以用 `systemctl is-active vsftpd` 确认状态，再用客户端连 `ftp://服务器IP:8090` 测一下上传。

## 还能改进的地方

- **不直接关防火墙。** 脚本里图省事用了 `systemctl stop firewalld`，生产环境应该改成放行端口：`firewall-cmd --permanent --add-port=8090/tcp`，被动模式还要再放行一段端口范围。
- **补上被动模式配置。** 客户端在 NAT 后面时，主动模式连不上，需要写死 `pasv_min_port` 与 `pasv_max_port`，并在防火墙上放行这一段。
- **开头加 `set -u`。** 变量名拼错时直接报错退出，而不是当成空字符串继续往下跑。

这个脚本的作用在于把"每一步为什么这么写"固定下来。换一台机器，改个密码就能用。