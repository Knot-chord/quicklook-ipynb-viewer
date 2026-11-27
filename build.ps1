# 构建 QuickLook.Plugin.JupyterNotebookViewer（改进版）
# 用法：
#   .\build.ps1              构建并打包 release\*.qlplugin
#   .\build.ps1 -Install     构建、打包，并安装到本机 QuickLook 插件目录
param(
    [switch]$Install,
    [string]$QuickLookPackageDir,
    [string]$Version = '1.0.1.1'
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$csproj = Join-Path $root 'src\QuickLook.Plugin.JupyterNotebookViewer.csproj'
$release = Join-Path $root 'release'
$bin = Join-Path $root 'src\bin\Release'

# 1) QuickLook 包目录（编译需要 QuickLook.Common / HtmlViewer）
if (-not $QuickLookPackageDir) {
    $pkg = Get-AppxPackage -Name 21090PaddyXu.QuickLook -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $pkg) { throw '未找到已安装的 QuickLook（Appx 包 21090PaddyXu.QuickLook）' }
    $QuickLookPackageDir = Join-Path $pkg.InstallLocation 'Package'
}
if (-not (Test-Path (Join-Path $QuickLookPackageDir 'QuickLook.Common.dll'))) {
    throw "QuickLook 包目录无效：$QuickLookPackageDir"
}

# 2) 编译
& dotnet build $csproj -c Release -v minimal --nologo "-p:QuickLookPackageDir=$QuickLookPackageDir"
if ($LASTEXITCODE -ne 0) { throw '构建失败' }
$dll = Join-Path $bin 'QuickLook.Plugin.JupyterNotebookViewer.dll'
if (-not (Test-Path $dll)) { throw '未找到构建产物 DLL' }

# 3) 生成 QuickLook 元数据
$metaSrc = Join-Path $root 'src\QuickLook.Plugin.Metadata.Base.config'
[xml]$meta = Get-Content $metaSrc
$meta.Metadata.Version = $Version
$meta.Metadata.Description = 'JupyterNotebook Viewer plugin for QuickLook (full-width layout patch).'
$metaFile = Join-Path $bin 'QuickLook.Plugin.Metadata.config'
$meta.Save($metaFile)

# 4) 打包 qlplugin（根目录：Metadata.config + DLL）
New-Item -ItemType Directory -Force $release | Out-Null
$stage = Join-Path $env:TEMP ('ipynb-qlp-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $stage | Out-Null
Copy-Item $dll $stage -Force
Copy-Item $metaFile $stage -Force
$qlp = Join-Path $release 'QuickLook.Plugin.JupyterNotebookViewer.qlplugin'
if (Test-Path $qlp) { Remove-Item $qlp -Force }
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $qlp -Force
Remove-Item $stage -Recurse -Force
Write-Output ('安装包: ' + $qlp)

# 5) 可选安装
if ($Install) {
    $pluginRoot = Join-Path $env:LOCALAPPDATA 'Packages\21090PaddyXu.QuickLook_egxr34yet59cg\LocalCache\Roaming\pooi.moe\QuickLook\QuickLook.Plugin\QuickLook.Plugin.JupyterNotebookViewer'
    New-Item -ItemType Directory -Force $pluginRoot | Out-Null
    Get-Process -Name QuickLook -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    Copy-Item $dll (Join-Path $pluginRoot 'QuickLook.Plugin.JupyterNotebookViewer.dll') -Force
    Copy-Item $metaFile (Join-Path $pluginRoot 'QuickLook.Plugin.Metadata.config') -Force
    Start-Process 'explorer.exe' -ArgumentList 'shell:AppsFolder\21090PaddyXu.QuickLook_egxr34yet59cg!Main'
    Write-Output '已安装，QuickLook 已重启'
}
