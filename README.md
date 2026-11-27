# QuickLook Jupyter Notebook 预览插件（改进版）

给 Windows [QuickLook](https://github.com/QL-Win/QuickLook) 的 `.ipynb` 预览：选中 notebook 按**空格**，直接看 markdown、代码和输出——不用打开 Jupyter，不执行代码，不联网。

> 四要素：**空格**（QuickLook 原生交互）· **铺满**（不再是一张固定 960px 的白纸）· **只读**（不执行 notebook）· **可回滚**（原版源码与安装包都在仓库里）。

| 环境 | 要求 |
|---|---|
| 系统 | Windows 10 / 11 |
| QuickLook | 4.5+（Store 版或安装版） |
| 运行时 | .NET Framework 4.7.2（系统自带/随 QuickLook） |
| 外部依赖 | **无**：不需要 Jupyter / Python / 联网 |
| 来源 | 基于 [zhangkaihua88/QuickLook.Plugin.JupyterNotebookViewer](https://github.com/zhangkaihua88/QuickLook.Plugin.JupyterNotebookViewer) 1.0.1 修改 |
| 许可 | Apache-2.0（保留上游版权声明，见 [NOTICE](NOTICE)） |

## 痛点

- Windows 上能预览 `.ipynb` 的 QuickLook 插件只有这一个，上游 2022 年后没再更新；
- 原版把 notebook 渲染成一张固定 `max-width: 960px` 的白色“纸”，QuickLook 窗口一大，右侧就露出一块背景，看起来像**错位**；
- notebook 里的 markdown、代码、LaTeX 公式本来都能渲染，偏偏被这个宽度问题毁掉第一眼观感；
- 想在别的机器上复现修复，得自己配 net472、QuickLook 引用和打包流程。

## 它怎么解决

不是重写渲染器，只修“面板尺寸”这一层：

| 改动 | 说明 |
|---|---|
| **页宽** | `nbv.js` 去掉 `max-width:960px`、`margin:auto` 和阴影，改成 `width:100%`、无边距，内容铺满窗口 |
| **背景** | `json2html.html` 的 `html/body` 改为 `margin:0; height:100%; background:#fff`，`#doc` 铺满，不再露底 |
| **初始窗口** | `PreferredSize` 从 1000×600 提升到 1280×800 |
| **编码检测** | 去掉 `UtfUnknown` 依赖，改用 BOM 感知的 UTF-8/UTF-16 解码，少一个 DLL |
| **编译目标** | net462 → net472，直接引用本机 QuickLook 4.5 的 `QuickLook.Common` / `HtmlViewer` |

渲染能力保持原版：Markdown、代码高亮（Prism）、`In [n]`/`Out [n]`、KaTeX 公式、图片输出、dataframe 表格。

## 它不管什么

| 不做 | 原因 |
|---|---|
| **不执行** notebook | 只解析 `.ipynb` JSON 并展示已保存的输出，不会运行 Python |
| **不渲染交互控件** | widgets、`ipywidgets`、可折叠输出等不会响应 |
| **不加载外部资源** | 不联网、不取远程图片/字体；本地图片按原样显示 |
| **不预览超大输出** | 超长输出/大数据表按 HTML 原样排版，可能很长，没有分页 |
| **不做编辑** | 只读预览，不能改单元格 |

## 给谁用

- 收/发 `.ipynb` 作业、实验报告，只想**快速确认内容和结果**；
- 机器上没装 Jupyter，或不想为看一眼 notebook 启动内核；
- 用 QuickLook 空格预览当日常习惯，希望 `.ipynb` 和 PDF/图片一样顺手；
- 想自己改样式、重新打包的人（源码、原版备份、构建脚本都在仓库里）。

## 安装（给使用者）

### 安装步骤

1. 到 [Releases](https://github.com/Knot-chord/quicklook-ipynb-viewer/releases) 下载 `QuickLook.Plugin.JupyterNotebookViewer.qlplugin`（或直接用仓库 `release/` 里的包）。
2. 确保 QuickLook 在后台运行，选中 `.qlplugin` 按 **空格**。
3. 在弹出面板点 **Install**。
4. 托盘图标 → 退出 QuickLook → 重新启动。

### 装完先验两件事

- 任意 `.ipynb` 按空格能出预览，且**内容铺满窗口**（不是中间一条白纸）；
- `In [n]` / `Out [n]`、代码高亮和公式正常。

## 效果

| 场景 | 原版 | 改进版 |
|---|---|---|
| 宽窗口下的 notebook | 白纸固定 960px，右侧露背景 | 内容铺满窗口 |
| 窗口初始尺寸 | 1000×600 | 1280×800 |
| 额外依赖 | 需要 `UtfUnknown.dll` | 无（已内置解码逻辑） |

## 来源与修改

- 上游：`zhangkaihua88/QuickLook.Plugin.JupyterNotebookViewer` 1.0.1（Apache-2.0）
- 本仓库：在其基础上修改并重新打包，**未提交上游**
- 修改文件与内容见 [NOTICE](NOTICE)；原版源码与 1.0.1 安装包保留在 `original/`

## 开发（给开发者）

### 从源码构建

```powershell
.\build.ps1              # 编译并打包到 release\*.qlplugin
.\build.ps1 -Install     # 编译、打包，并安装到本机 QuickLook 插件目录
```

依赖：.NET SDK（支持 net472）、本机已安装 QuickLook 4.5+。脚本用 `Get-AppxPackage` 自动定位 QuickLook 包目录，不需要手改路径。

### 目录结构

```
仓库根
├─ build.ps1                    编译 + 打包 qlplugin（-Install 可直接安装）
├─ src/                         新版源码（已修改）
│  ├─ Plugin.cs                 入口：认领 .ipynb、窗口尺寸、HTML 生成
│  ├─ Resources/
│  │  ├─ json2html.html         页面模板（全宽白底）
│  │  ├─ nbv.js                 notebook → HTML 渲染（页宽已改）
│  │  └─ *.min.js / *.min.css   离线 marked / Prism / KaTeX
│  └─ QuickLook.Plugin.JupyterNotebookViewer.csproj
├─ original/                    原版备份（上游 1.0.1，未修改）
│  ├─ src/                      原版源码
│  └─ QuickLook.Plugin.JupyterNotebookViewer-1.0.1.qlplugin
├─ release/
│  └─ QuickLook.Plugin.JupyterNotebookViewer.qlplugin   新版安装包
├─ NOTICE                       来源与修改说明
└─ LICENSE                      Apache-2.0
```

### 回滚原版

装 `original/QuickLook.Plugin.JupyterNotebookViewer-1.0.1.qlplugin`，或从 `original/src` 重新编译。

## 许可

Apache-2.0（见 [LICENSE](LICENSE)）。上游版权归 zhangkaihua88，修改部分由 Knot-chord 维护；保留原版权声明与 NOTICE。
