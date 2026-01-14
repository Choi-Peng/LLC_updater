# Limbus Company 中文本地化语言包更新器
**适用于 macOS 上使用 CrossOver 的玩家**，支持自动安装/更新中文语言包与字体。

> 所用语言包及字体由 [都市零协会](https://github.com/LocalizeLimbusCompany) 提供，
> 遵循 [CC BY-NC-SA 4.0 协议](https://creativecommons.org/licenses/by-nc-sa/4.0/)（**禁止商业使用**）。
> 本工具仅从 GitHub 官方仓库下载资源，未使用零协会主服务器。

资源来源：
- [语言包](https://github.com/LocalizeLimbusCompany/LocalizeLimbusCompany/releases/latest)
- [字体（GitHub raw）](https://raw.githubusercontent.com/LocalizeLimbusCompany/LocalizeLimbusCompany/refs/heads/main/Fonts/LLCCN-Font.7z)

> Windows 用户请使用都市零协会工具箱：[LLC_MOD_Toolbox](https://github.com/LocalizeLimbusCompany/LLC_MOD_Toolbox)

## 用法
确保可访问 GitHub（必要时配置代理）：
```bash
./LLC_Updater.sh
```

## 选项
- -b <bottle_path>: 设置 CrossOver 瓶路径（默认 ～/Library/Application Support/CrossOver/Bottles/Steam）
- -r <root_path>: 设置游戏根目录（默认自动推导）
- -h: 显示帮助
