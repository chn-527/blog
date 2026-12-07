---
title: "用 Hugo + GitHub Actions 从零搭一个自己的博客"
date: 2026-12-07
draft: false
tags: ["Hugo", "GitHub Actions", "Pages"]
ShowToc: true
---

## 为什么选 Hugo

Hugo单个二进制文件，不依赖 Node 环境；
构建按毫秒算；
配置简单，只有一个 TOML。


## 本地跑通

```bash
hugo new site blog
cd blog
hugo new posts/hello-world.md
hugo server -D
```


## 推到 GitHub

```bash
git init
git add .
git commit -m "first commit"
git branch -M main
git remote add origin git@github.com:chn-527/blog.git
git push -u origin main
```

## GitHub Actions 自动部署

1. `.github/workflows/hugo.yml` 里拆两个 job：`build` 跑 `hugo --minify`，`deploy` 用 `actions/deploy-pages` 发布。

2. 关键配置：`permissions` 要给 `pages: write` 和 `id-token: write`，`deploy` 用 `needs: build` 保证顺序。

3. 配好后本地只 `git push`，构建和发布全在云端，30 秒内网站自动更新。


## 自定义域名

阿里云解析这样配：

1. 主机记录 `@`，4 条 A 记录指向 `185.199.108.153`、`185.199.109.153`、`185.199.110.153`、`185.199.111.153`

2. 主机记录 `www`，CNAME 指向 `chn-527.github.io`

3. 在仓库 Settings → Pages 填自定义域名。


## 踩过的三个坑

1.根域名不能用 CNAME：
最初把 `@` 配成 CNAME，HTTP 能访问，但 Pages 的 DNS 校验一直卡在 "DNS Check in Progress"，证书签不下来。换成 4 条 A 记录后立刻通过。

2.校验卡住时 Remove 重加比反复 Save 有效。
已保存的域名再点 Save 是灰色的，不会重新校验；点 Remove 清空状态再填回去保存，等于重置状态机。

3.Hugo 必须带 extended：
普通版编译 SCSS 主题会失败，`hugo version` 输出里没有 `+extended` 就是装错了包。


## 现在的写作流程

```bash
hugo new 目录名/文章名.md
git add .
git commit -m "新增：文章名"
git push
```