# Derelict Signal

原创 2D 俯视射击原型。清空房间后从右侧出口推进，三个房间使用不同的掩体布局。
WASD 移动，鼠标瞄准，左键射击，结束后按 R 重开。

项目使用 Godot 4.7.2 Standard、GDScript 和 Compatibility 渲染器。
需要同版本的 Linux x86_64 和单线程 Web 导出模板。Makefile 默认使用
`~/.local/bin/godot-4.7.2`，可以用 `make GODOT=/path/to/godot check` 指定其他安装位置。

- `make check` 导入项目并无界面运行主场景 120 个迭代。
- `make web` 导出到 `build/web/`。将整个目录复制到试玩电脑，在其中运行
  `python3 -m http.server 3000 --bind 127.0.0.1`，然后用浏览器打开
  `http://127.0.0.1:3000/`。在本机也可以运行 `make serve`。
- `make linux` 导出到 `build/linux/`。将整个目录复制到有图形桌面的 x86_64 Linux，
  然后运行 `./derelict-signal.x86_64`。

## GitHub Pages

推送到 `main` 后，GitHub Actions 会运行无界面启动检查，导出单线程 Web 版并发布。
仓库的 **Settings → Pages → Source** 设为 **GitHub Actions**。

[打开浏览器试玩](https://frosttear.github.io/derelict-signal/)
