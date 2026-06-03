# Johnny Music

一个原生 SwiftUI iOS 音乐播放器，直接调用 Johnny Blog API 的音乐接口。

## 功能

- 从 `/music` 加载音乐列表，支持分页、搜索和分类筛选
- 使用 `AVPlayer` 播放远程音乐
- 下载 MP3 到 App 本地 Documents 目录，之后播放会优先使用本地文件
- 底部迷你播放器，支持播放/暂停、上一首、下一首、进度拖动
- 默认 API：`https://api.johnnyallen.blog`
- 设置页可切换 API 地址，例如本机局域网 API：`http://192.168.1.23:3001`

## 在手机上运行

1. 用 Xcode 打开 `JohnnyMusic.xcodeproj`
2. 选择 `JohnnyMusic` scheme
3. 连接 iPhone，选择你的手机作为运行目标
4. 在 Signing & Capabilities 里选择你的 Apple Development Team
5. 点击 Run

如果使用本地 API，手机不能访问电脑上的 `localhost`。请在 App 设置里填电脑的局域网 IP 地址。
