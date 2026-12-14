# 随风倒

基于 [Astro](https://astro.build/) + [Fuwari](https://github.com/saicaca/fuwari) 主题的个人网站，部署在 GitHub Pages（自定义域名 `blog.zzmzzm.top`）。

## 写一篇文章

1. 在 `src/content/posts/` 新建 `.md` 文件（文件名就是 URL，用英文小写+连字符），或运行：

   ```bash
   npm run new-post -- 2026-12-14-hello
   ```

2. 文件开头写好 frontmatter：

   ```yaml
   ---
   title: 文章标题
   published: 2026-12-14
   description: 一句话摘要
   image: ''
   tags: [随笔]
   category: ''
   draft: false
   lang: ''
   ---
   正文……
   ```

   - `draft: true` 时不会发布（本地 `npm run dev` 仍可见）
   - `image` 可填封面图 URL（图床地址）

3. 本地预览：

   ```bash
   npm run dev
   ```

4. 发布：双击仓库根目录的 **`publish.cmd`**（自动 add → commit → push），GitHub Actions 会自动构建部署，1~2 分钟后上线。

## 相册

编辑 `src/data/gallery.json`，每一项：

```json
{ "src": "图片URL", "title": "标题", "description": "说明" }
```

图片用 PicGo 上传到图床仓库 `ZZMXQ/public`，复制 `https://cdn.jsdelivr.net/gh/ZZMXQ/public@main/...` 地址。

## 音乐播放器（点歌）

编辑 `src/data/songs.json`：

```json
[
  { "title": "歌名", "artist": "歌手", "url": "音频直链" }
]
```

行为：随机播放、一轮内不重复、一轮播完重新洗牌；可播放/暂停（停止）、下一首、拖动进度条；移动端不显示。数组为空时不显示播放器。

## 功能说明

- 搜索：Pagefind（仅 `npm run build` 后的产物里有索引，`npm run dev` 下是假结果）
- 发文日历：`/calendar/`，按文章 `published` 日期生成年度热力图，点某天列出当天文章
- 主题色：访客可在右下角调色盘里改（`hue` 设定默认蓝色）；深浅色可切换并记住
- 鼠标指针：松开/按住两种样式（图片在 `src/styles/cursor.css` 里换链接）

## 部署

推送到 `main` 分支后由 `.github/workflows/deploy.yml` 自动构建并发布；GitHub 仓库 Settings → Pages → Source 需选 **GitHub Actions**。自定义域名的 CNAME 文件在 `public/CNAME`。
