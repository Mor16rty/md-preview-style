# Markdown Preview Comment Style（Markdown 预览注释样式）

覆盖 VS Code **Markdown 预览**中代码块注释的内置样式：

- 注释颜色：内置亮绿 `#57A64A`（深色）/ `#008000`（浅色）→ 改为柔和灰蓝 **`#9DB8CC`**
- 去掉斜体（`font-style: normal`）
- 覆盖范围：`//`、`/* */`、`/** */`（doctag）与引用块（quote）

## 样式文件在哪里？

**一键打开（推荐）**：按 `Ctrl+Shift+P` 打开命令面板，运行
**Markdown 注释样式: 打开注释样式 CSS**，直接在编辑器中打开样式文件。

**完整路径**（`%USERPROFILE%` 代表你的用户目录，在文件资源管理器地址栏粘贴即可自动展开；目录名中的 `<版本>` 随插件版本变化）：

```text
%USERPROFILE%\.vscode\extensions\local.md-preview-comment-style-<版本>\markdown-preview-comment.css
```

也可以点击插件详情页右侧 Installation 区块的 **Size** 一行，用资源管理器打开插件安装目录（悬停可看到完整路径）。

> 为什么这里的路径不是可点击的超链接？VS Code 出于安全限制，插件详情页的 README
> 只允许 `http` / `https` / `mailto` 超链接，本地文件路径无法做成可点击链接。
> 所以提供上面三种打开方式。

## 自定义

- **换颜色**：打开样式文件，把 `#9DB8CC` 改成你喜欢的颜色，重新打开/刷新 Markdown 预览即生效
- **恢复默认**：在扩展面板卸载本插件即可

## 生效范围

通过官方扩展点 `markdown.previewStyles` 注入，对所有工作区的 Markdown 预览全局生效，VS Code 升级不会丢失。

## 构建 / 安装（从本仓库）

```powershell
powershell -ExecutionPolicy Bypass -File .\build-vsix.ps1          # 生成 dist\md-preview-comment-style-<版本>.vsix
code --install-extension .\dist\md-preview-comment-style-<版本>.vsix # 安装（或 VS Code 扩展面板 → ... → 从 VSIX 安装）
```

安装后重载窗口（`Developer: Reload Window`）生效。
