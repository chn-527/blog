+++
date = '2026-12-07T11:00:00+08:00'
draft = true
title = '博客写作流程备忘'
+++

## 站点：https://chenops.cn　本地目录：`D:\blog\content\drafts\writing-workflow`　仓库：chn-527/blog
这份文件放在 `D:\blog\content\drafts\writing-workflow.md`，忘了随时打开看。


## 注意

若放在 `D:\blog` 根目录（`D:\blog\writing-workflow.md`），这个位置是仓库里的说明文件，不会被 Hugo 当成文章发布，
只是仓库里的一个普通 Markdown 文件，Hugo 只处理 `content\` 目录，所以不会生成网页，线上站点一点变化都没有

如果放在 `D:\blog\content\writing-workflow.md`：Hugo 会把它当成一篇文章编译，但它没有文章头部`+++` 那几行元信息，
会生成一个没标题、没日期、从首页列表看不到的奇怪页面，还可能被搜索引擎抓到。

我选择把这份文件放在 `D:\blog\content\drafts\writing-workflow.md`，然后添加上文章头部`+++` 那几行元信息，设置draft=true，列为草稿


## 一、认清楚目录长什么样

```
D:\blog
├── content\                     ← 所有文章都在这里
│   ├── about.md                 ← 关于页（/about/）
│   ├── linux\                   ← Linux 类文章（/linux/）
│   │   └── _index.md            ← 这个栏目的标题和导语，不要删
│   ├── mysql\                   ← MySQL 类文章（/mysql/）
│   │   └── _index.md
│   ├── ops\                     ← 自动化运维类文章（/ops/）
│   │   ├── _index.md
│   │   └── hugo-github-pages-blog.md   ← 已发布的那篇
│   └── drafts\                   ← 草稿目录，里面的文件都是草稿，不会显示在网站上
├── themes\PaperMod\             ← 主题，不要动
├── hugo.toml                    ← 站点配置（标题、菜单、分页都在这里）
└── .github\workflows\hugo.yml   ← 自动部署脚本，不要动
```

**规则**：文章放在哪个目录，网址就以哪个目录开头。

| 文件位置 | 生成网址 |
|---|---|
| `content\linux\nginx.md` | `https://chenops.cn/linux/nginx/` |
| `content\mysql\slow-query.md` | `https://chenops.cn/mysql/slow-query/` |
| `content\ops\ansible.md` | `https://chenops.cn/ops/ansible/` |

---

## 二、开两个 PowerShell 窗口

这是个关键习惯

- **窗口 A**：跑本地预览，`hugo server` 会一直占着这个窗口，里面什么都不能干
- **窗口 B**：执行 Git 命令（`git add`、`git commit`、`git push`）

注意：两个窗口必须都先进入项目目录：

```powershell
cd D:\blog
```

---

## 三、新建一篇文章

**命令**

```powershell
hugo new 目录名/文件名.md
```

**这条命令干了什么**：它读取 `archetypes\default.md` 这个模板文件，按照模板自动生成一个新 Markdown 文件，并且**自动填好日期和标题**（标题就是从文件名转换来的）。所以后面你会看到文件里已经有 `date` 和 `draft` 了，不用手写。

**文件名怎么起**（很重要，因为文件名直接变成网址）

- 用小写英文，单词之间用连字符 `-`
- 不要用中文、不要用空格、不要用下划线、不要用大写
- 好：`nginx-load-balance.md`、`mysql-backup.md`、`ansible-playbook.md`
- 差：`nginx 负载均衡.md`（有空格，网址变 `%20`）、`Nginx负载均衡.md`（中文，网址会变成一长串编码）

文件名起错了不用重来，可以改名（见第九节“改文件名”）。

---

## 四、打开文件写正文

```powershell
notepad content\目录名\文件名.md
```

也可以用 VS Code，或者直接在资源管理器双击（右键「打开方式」选记事本）。

**生成的文件长这样，上半部分是“元信息”，下半部分才是正文：**

```markdown
+++
date = '2026-12-07T15:20:31+08:00'
draft = true
title = 'Nginx Load Balance'
+++

正文从这里开始写……
```

### 上半部分每个字段是什么意思

| 字段 | 作用 | 怎么改 |
|---|---|---|
| `title` | 网页上显示的大标题 | 改成中文，比如 `'Nginx 负载均衡配置'`。**注意用引号包住** |
| `date` | 发布时间，决定文章在列表里的排序，也显示在标题下面 | 一般不用改，`hugo new` 自动填的是当前时间 |
| `draft` | **草稿开关**，见下方详解 | `true` 或 `false`，只改这个词 |

### draft 详解

```
draft = true   →  草稿：本地能看见，线上不发布
draft = false  →  正式：本地和线上都能看见
```

具体说：

- `draft = true` 时，运行 `hugo server -D` 能看到它（`-D` 的意思就是“把草稿也渲染出来”），但 GitHub 上自动构建用的是 `hugo --minify`，**不带 `-D`**，所以这个文件不会被发布到线上，网址会返回 404
- 好处：写到一半、或者不想让别人看到的内容，就保持 `true`，随时能本地预览又不污染线上
- 要正式发布，就把这个单词改成 `false`

**注意格式**：`draft = true` 中间要有空格（等号两边各一个）。写成 `draft=true` 或 `draft =true` 大概率还会生效，但不规范，容易出错。

### 两种头部格式别混用

你可能看到别人的文章头部是 `---` 包起来的（YAML 格式），你现在的是 `+++`（TOML 格式）。两种 Hugo 都认，**但一个文件里只能从头用一种到尾**，不能上面 `+++` 下面 `---`。

### 可以额外加的几个字段（不加也能发）

```markdown
+++
title = 'Nginx 负载均衡配置'
date = '2026-12-07T15:20:31+08:00'
draft = false
tags = ["Nginx", "Linux"]     ← 标签，显示在页面底部，可点击
ShowToc = true                ← 显示右侧目录（长文章建议 true）
+++
```

---

## 、写正文的几个硬性规矩

**① 代码块必须成对**

写命令要包在三个反引号里：

```
     ```bash
     systemctl status nginx
     ```
```

- **开头行**：三个反引号 + 语言名（`bash` 表示命令、`yaml`、`toml`、`ini`），**同一行**
- **结束行**：只有三个反引号，单独一行，前后不能有字

语言名（也叫代码块语言标识）只负责一件事：告诉渲染器 “这段是什么语言”，渲染器再按规则给命令、字符串、注释上不同颜色。
建议：
1. **不确定就别写语言名**。`\`\`\`` 后面空着，Hugo 会当成纯文本渲染，内容一字不差，只是没有彩色高亮。这比写错安全。
2. **贴报错日志、终端输出**时，用 `text` 最合适，因为里面没有语法，套 `bash` 反而会把随机颜色标得乱七八糟。

最容易犯的错：结束的反引号粘在最后一条命令后面（`hugo server -D```），这样代码块关不掉，后面的标题和文字会全部变成灰色代码。

**自查办法**：数全文的反引号，必须是 **偶数**（2、4、6…）。奇数就一定有一处没闭合。

**② 标题用 `##`，不要用 `#`**

`#` 是文章大标题，Hugo 已经用 `title` 字段自动生成，正文里再用 `#` 会出现两个大标题。正文分级从 `##` 开始，往下再分 `###`。

**③ 列表的编号后面要跟空格**

```
1. 第一步
2. 第二步
```

写成 `1.第一步`（数字直接贴文字），Markdown 不认，只会当成普通文字。

**④ 插图片**

先把图片放到 `D:\blog\static\images\` 目录（没有就新建），然后在正文里写：

```markdown
![截图说明](/images/nginx.png)
```

- `static` 目录下的文件不会被 Hugo 处理，原样复制到网站根目录，所以路径写 `/images/xxx.png`
- 中括号里是图片说明（鼠标悬停显示，也是无障碍描述）；小括号里是路径
- 图片文件名同样用英文小写

---

## 五、本地预览

**窗口 A** 里执行：

```powershell
hugo server -D
```

**这条命令干了什么**：启动一个本地网页服务器，把 `content` 里的 Markdown 实时编译成网页，监听 1313 端口。`-D` 是 `--buildDrafts` 的简写，意思是“草稿也一起渲染”。

看到这行就成功了：

```
Web Server is available at http://localhost:1313/ (bind address 127.0.0.1)
Press Ctrl+C to stop
```

然后浏览器打开 `http://localhost:1313`（注意是 `http`，不是 `https`）。

**这个模式的好处**：你保存文件，浏览器自动刷新，不用手动重启。

**要停就按 `Ctrl + C`**（在窗口 A 里按），1313 随即失效。

**发布前在这看一眼四件事**：

1. 标题、日期显示对不对
2. 代码块是深色框、命令有彩色高亮，框外紧接着下一个标题
3. 列表有编号和缩进
4. 菜单点进去能找到这篇文章

---

## 六、改成正式发布

把 `draft` 改成 `false`，保存。

```markdown
draft = false
```

改完刷新本地预览，一切都好就可以推送了。

---

## 七、推送三连（窗口 B）

### 第 1 步：看看改了哪些东西

```powershell
git status
```

**这条命令干了什么**：对比“工作区”和“最后一次提交”，列出所有变动。常见三种状态：

| 输出里的关键字 | 含义 |
|---|---|
| `Changes not staged for commit`（红色） | 改过但还没装箱 |
| `Untracked files`（红色） | 新文件，Git 还不认识 |
| `Changes to be committed`（绿色） | 已经装好箱，等打包 |

### 第 2 步：装箱

```powershell
git add .
```

**这条命令干了什么**：把当前目录下所有变动（新增、修改、删除）放进“暂存区”。暂存区好比一个待发的箱子，`git add` 就是把东西搬进箱子，但还没封箱。

`add` 后面那个点 `.` 表示“当前目录及所有子目录”，代表全部。**注意 `add` 和 `.` 之间有一个空格**，打成 `git add.` 会报错 `'add.' is not a git command`。

### 第 3 步：封箱

```powershell
git commit -m "新增：Nginx 负载均衡配置"
```

**这条命令干了什么**：把箱子里的内容打成一个不可修改的快照，存进本地版本库，同时留下一句说明。`-m` 后面双引号里就是这句说明，写清楚这次干了什么，方便以后回看。

说明建议照这个格式：`新增：xxx`、`修正：xxx`、`删除：xxx`。

### 第 4 步：送出去

```powershell
git push
```

**这条命令干了什么**：把本地这些快照上传到 GitHub 仓库。推送成功后，GitHub 检测到 `main` 分支有新提交，就会自动触发构建部署。

看到这样的输出就是成功了：

```
To github.com:chn-527/blog.git
   502150d..851fe0b  main -> main
```

---

## 八、等 30 秒，验收

**① 看构建有没有成功**

打开 https://github.com/chn-527/blog/actions

最新一条记录：**绿勾**＝部署成功；**红叉**＝构建失败，点进去看日志里的红色报错，多半是 Markdown 语法问题（比如代码块没闭合、头部 `+++` 写错）。

**② 打开线上地址核对**

- 首页 `https://chenops.cn/` 应出现新文章卡片
- 栏目页 `https://chenops.cn/ops/` 应列出这篇文章
- 文章页 `https://chenops.cn/ops/nginx-load-balance/` 应能正常显示

**③ 看不到新内容时**，先按 `Ctrl + F5` 强制刷新浏览器（Pages 有 CDN 缓存，可能还是旧的）。

---

## 九、常用命令速查

| 命令 | 干什么 |
|---|---|
| `hugo new ops/xxx.md` | 按模板新建一篇文章 |
| `hugo server -D` | 启动本地预览（含草稿），占住窗口 |
| `hugo` | 手动生成一次 `public\` 目录（平时不用，云端会自动做） |
| `git status` | 看有哪些改动 |
| `git add .` | 把改动放进暂存区 |
| `git commit -m "说明"` | 打成本地版本快照 |
| `git push` | 上传到 GitHub |
| `git log --oneline -5` | 看最近 5 次提交记录 |
| `git restore .` | **放弃**所有未提交的修改（救急用，慎用） |

**改文件名**（顺便把网址也改了）：

```powershell
git mv "content\ops\旧名字.md" "content\ops\新名字.md"
```

**删除一篇文章**：

```powershell
git rm content\ops\xxx.md
```

---

## 十、常见问题

**本地 1313 打不开**
窗口 A 里 `hugo server` 是不是关了或按了 `Ctrl+C`？重新 `hugo server -D`。若提示端口被占用（`bind: Only one usage of each socket address`）：

```powershell
netstat -ano | findstr :1313
taskkill /PID 数字 /F
```

**文章没出现在列表里**
三种可能：① `draft` 还是 `true`（线上不显示，但本地 `-D` 能看到）② 文件放错目录（必须放在 `linux`/`mysql`/`ops` 里，放 `content` 根目录不会进任何栏目）③ 忘了 `git push`。

**代码块变成一片灰字、标题被吞进去**
反引号没闭合。按第四节第 ① 条自查，数反引号是否为偶数。

**推送时报 `warning: LF will be replaced by CRLF`**
不是错误，是 Windows 换行符提示，无视即可。

**推送报 `Permission denied (publickey)`**
SSH 配置出问题，检查 `C:\Users\86136\.ssh\config` 里是否还有这三行：`HostName ssh.github.com` / `Port 443` / `User git`，并用 `ssh -T git@github.com` 测连通。

**推送报 `rejected` / `non-fast-forward`**
本地和 Github 有冲突，多半是在网页上直接改过文件。先 `git pull --rebase` 再 `git push`。

---

## 十一、发布前自查清单

写每一篇都过一遍这六条：

- [ ] 文件名是英文小写加连字符，没有空格和中文
- [ ] `title` 是中文、有引号
- [ ] `draft` 已经是 `false`
- [ ] 代码块的反引号是偶数个，深色框显示正常
- [ ] 本地 `hugo server -D` 里看过了，标题、列表、图片都正常
- [ ] `git status` 里只有本次该出现的文件，没有 `public\`、`resources\` 这类目录

## 十二、构建GitHub 主页

主页地址：https://github.com/chn-527

### 六项资料（右上角头像 → Settings → Public profile）

| 字段 | 填什么 |
|---|---|
| Profile picture | 干净背景的半身照，不要默认头像 |
| Name | Chen Haonan，拼音利于检索 |
| Bio | 运维方向 | Linux · MySQL · 自动化运维 | 泰山学院 2027 届 |
| Location | Tai'an, China |
| Website | https://chenops.cn ，把博客挂出来 |
| Public email | 与简历一致的那个邮箱 |

### Pin 置顶仓库

个人主页右侧 Pinned 区块右上角 `Customize your pins` → 勾选 blog → Save pins。
Settings 里找不到它，这是主页上的操作。

同时进仓库详情页右栏 About → 齿轮，补三样：

- Description：个人技术博客源码，Hugo + GitHub Actions 自动部署
- Website：https://chenops.cn
- Topics：hugo、github-pages、blog、linux（逐个回车添加）

### 主页 README（效果最明显）

新建仓库，名称必须等于用户名：`chn-527`。
不要叫 `chn-527.github.io`，那会覆盖现有 Pages 域名配置。

勾 Public + Add a README，然后把自我介绍写进 README.md，主页顶部就会显示这段内容，而不是空白。


### 三个已经踩过的坑

1. `draft = true` 只控制"不发布"，不负责隐藏；本地预览必须加 `-D` 才能看到草稿。
2. `date` 写成未来时间等于文章不存在，Hugo 不报错、直接跳过；用 `hugo new` 自动填当前时间即可避免。
3. 页面返回 200 但内容不对时，先看页面标题。正常是"文章名 | Chen Ops"，如果只有"Chen Ops"，说明这是兜底 404 页，页面根本没生成。

### 判断文章到底发没发出去

打开 https://chenops.cn/sitemap.xml ，里面列出所有已发布页面的完整地址。
列表里没有那篇，说明构建时就跳过了，回头查 draft 和 date。

