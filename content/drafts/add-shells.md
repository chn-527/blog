+++
date = '2026-12-11T18:53:44+08:00'
draft = true
title = 'Add Shells'
+++

# 给博客加脚本和文章的六个步骤

## 第 1 步：把脚本放进 static/files

```
cd D:\blog
mkdir static\files
```

- **不要写成 `mkdir /static/files`**。PowerShell 会把开头的 `/` 当成当前盘符的根，建成 `D:\static\files`，位置就错了。要么用相对路径 `static\files`，要么用 `.\static\files`。
- 建完后确认它落在 `D:\blog\static\files`，看命令回显的 “目录:” 是不是 `D:\blog\static`。
- 把 `.sh` 文件拖进 `files` 里，不是 `static` 外面。
- 用 VS Code 打开每个脚本，看右下角：`CRLF` 要点一下改成 `LF` 再保存。Windows 记事本存出来的一定是 CRLF，到 Linux 上会报 `bad interpreter: ^M`。
- 用 `dir D:\blog\static\files` 确认文件名，注意 Windows 默认隐藏扩展名，别存成 `ftp.sh.txt`。

## 第 2 步：本地验证下载链接

```
hugo server -D
```

- 看终端里的 `Static files` 那一行，数字要和文件数量对上，是 `0` 就说明没放对位置。
- 浏览器直连 `http://localhost:1313/files/文件名.sh`，能显示或下载才算通过。
- 这一步不通就别往下走，推到线上也一样是 404。

## 第 3 步：写文章

```
hugo new content/ops/文件名.md
```

front matter 两种格式不能混：

表格

| 分隔符 | 格式 | 写法 |
| --- | --- | --- |
| `+++` | TOML | `key = value` |
| `---` | YAML | `key: value` |

模板默认是 `+++`，所以字段一律用等号。`title: "xxx"` 放进 `+++` 里会报 `toml: expected '=' after key`。

文章正文里放下载链接：

```
[下载脚本](/files/文件名.sh)
```

- **必须 `/` 开头**。写 `files/ftp.sh` 会被解析成 `/ops/文章名/files/ftp.sh`。
- 别写 `static/files/...`，`static` 目录在构建后会消失，URL 里没有它。
- 链接里的文件名要和 `static/files` 里的**逐字一致**，包括大小写和连字符。

写的顺序建议：解决什么问题 → 脚本拆成几块讲 → 完整贴一次代码 → 怎么用 → 遇到的问题 → 还能改进什么。

写的时候 `draft = true`，定稿再改 `false`。

## 第 4 步：本地预览

- 打开 `http://localhost:1313/ops/`，新文章应该出现在列表里。
- 点进文章，看标题、代码块、表格渲染是否正常。
- 点 “下载脚本”，确认能下载，不是 404。
- 看终端有没有 `ERROR`。`toml: expected '='` 这类报错会直接让页面变成一个报错页，不显示文章内容。

## 第 5 步：提交推送

```
git status
git add .
git commit -m "添加 XXX 文章"
git push
```

- commit 消息用动词开头、说清改了什么，比如 `添加 FIFO 并发扫描文章`。别写 `update`、`修改`、`111`。
- 一次 `add .` 提交多个文件是正常的，它们共用一条提交记录，不是错误。
- 只 `commit` 不 `push`，GitHub 上什么都看不到。
- 推完去 `github.com/chn-527/blog/actions` 看最新一次是否变成绿色对勾，约 25 秒。

## 第 6 步：线上验收

三个地址都过一遍：

- `https://chenops.cn/files/文件名.sh` — 能下载
- `https://chenops.cn/ops/` — 文章在列表里
- 点进文章，下载链接能点开

---

## 附：卡住时的排查顺序

表格

| 现象 | 先查什么 |
| --- | --- |
| 本地 404 | `Static files` 计数是不是 0；文件名对不对；链接有没有 `/` 开头 |
| 页面显示报错文字 | front matter 语法，`+++` 里有没有混进冒号 |
| 线上 404、本地正常 | 文件名大小写，Linux 区分大小写 |
| Actions 红色 ✗ | 点进去看 build 日志，多半是某篇文章 front matter 写错 |
| 仓库有文件但线上没变 | Actions 没跑或跑失败了，不是推送失败 |
| 文章不显示 | `draft = true` 没改成 `false` |

---

六个步骤里，真正容易出错的只有三处：**`/static` 的斜杠、`+++` 里的冒号和等号、链接少写开头的 `/`**。这三个坑你都踩过了，记进草稿里比记命令本身更有用。s