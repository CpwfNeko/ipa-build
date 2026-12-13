# 空壳模板：把 AI 写的代码变成能装的 App

## 目录结构（不能改名）
- src/          放 .m 和 .h 源文件
- res/          Info.plist（App 的名字、版本、权限）、entitlements.plist（签名用）
- build.sh      打包脚本，不用改
- .github/workflows/build.yml   GitHub 自动打包的说明

## 用法
1. 让 AI 把全部 .m/.h 放进 src/，修改 res/Info.plist 里的 CFBundleIdentifier 和 CFBundleDisplayName。
2. 整个文件夹上传到 GitHub 仓库。
3. Actions 跑完，下载 artifact 里的 ipa，用 TrollStore 安装。

## 编译失败怎么办
复制报错里第一段红字，原样贴回给 AI，让它改。不要自己猜。
