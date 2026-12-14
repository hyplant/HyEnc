# 🔐 HyEncSK

<big>**开源的简易加解密脚本**</big>  
<small><small>（原闭源且仅在内部使用的“HyEncR一键加解密”的延续）</small></small>  

## 📖 介绍

[HyEncSK](https://github.com/hyplant/HyEnc) 是一个基于 Bash 脚本调用 OpenSSL CLI 的简易文件加解密工具。  
**安全的加密格式受 `.sukisu` 文件的启发**，按照该格式进行封装，但可以使用自定义密钥。脚本自动生成随机偏移量，确保加密安全。  
  
**⚠️ 此脚本仅针对于文件传输过程中的安全，由于密钥以明文保存在本地，不能用于保护本地文件。**  
<big>**⚠️ 此脚本尚处于实验性阶段，由于作者技术有限，可能存在的意外情况包括但不限于：加密后无法解密、清除临时文件时误删文件、出现指令注入。请谨慎使用！**</big>  
  
在 Windows 平台上，脚本需要一套 MSYS2 运行时环境，并提供右键菜单集成，以便在桌面环境中对文件进行一键加密或解密。  
  
脚本全部逻辑使用 Bash 编写，实际加解密通过 Openssl 完成，Bat 仅作为 Windows 平台的入口。  

### ✨ 总体功能

- 📁 **文件加解密**：提供 `Encrypt` / `Decrypt` 两个子命令，对指定文件进行加密或解密。  
- 🧩 **加解密模式**：`skth`、`skm1`、`encr2`、`legacy` 四种模式，兼容旧的一代和二代 `.encR` 文件。  
- 🔑 **密钥管理**：通过 `SetKey` 子命令切换当前使用的密钥，支持图形化 CLI 交互式选择。  
- 🛡️ **安全性和完整性校验**：  
  - ✅ `skth` 偏移量随机生成，使用 GCM 自带的认证标签校验，更安全，推荐使用。  
  - ✅ `skm1` 偏移量随机生成，使用 GCM 自带的认证标签校验和文件大小验证，最安全，但大小计算有额外开销。  
  - ⚠️ `encr2` 密钥和偏移量基于 `文件名/文件大小` 派生，文件尾附带 SHA-256 校验，安全性要求文件不重名。  
  - ⚠️ `fpt` 使用 CBC 加密，随机偏移量，比较安全，且简易快速，但无完整性校验。  
  - ❌ `legacy` 纯 CTR 密文流，固定密钥和偏移量，无校验，不安全。  
- 🖱️ **Windows 右键菜单集成**：安装后可通过资源管理器右键菜单直接加密/解密文件。  

### 📦 加密格式

| 模式 | 加密算法 | 密钥 | 输出后缀 | 文件结构 | 面向 |
| --- | --- | --- | --- | --- | --- |
| `skth` | AES-256-GCM | 直接密钥、随机偏移量 | `.sukisu` | "SKTH" + IV(12B) + 密文 + Tag(16B) | sukisu被官方用于 `.zip` 压缩包，实际可用于任何格式，无大小限制，推荐使用。 |
| `skm1` | AES-256-GCM | 直接密钥、随机偏移量 | `.sukim1` | "SKM1" + IV(12B) + Size(8B) + 密文 + Tag(16B) | m1被官方用于图片文件，适用于单个不太大的文件。 |
| `encr2` | AES-256-CTR | 主密钥 HKDF-SHA256 派生 | `.encR` | 密文 + Hash(32B) | 兼容 v2 版本，可一定程度上保证安全性。 |
| `legacy` | AES-256-CTR | 直接密钥和偏移量 | `.encR` | 纯密文 | 仅用于旧版 v1 的兼容格式，不安全，一般不建议使用。 |
| `fpt` | AES-256-CBC | 直接密钥、随机偏移量 | `.fpt` | IV(16B) + 密文 | fpt被官方用于 `.zip` 压缩包，比较安全，但没有完整性验证。 |

> 🔸 注意：`encr2` 与 `legacy` 的输出后缀同为 `.encR`，但内部格式不同，互不兼容。

### 💻 兼容平台

- 🪟 **Windows**：主要支持平台，已通过测试。有预编译的 MSYS2 和 Openssl-GCM 可供使用。
- 🐧 **Linux / 其它类 Unix**：尝试支持中，未经过测试。Bash 脚本理论可运行，Openssl-GCM 需要自己编译。

### 🗂️ 项目结构

```Text
HyEncSK/                    # 项目根目录
├── main.bat                # ├── Windows 入口包装程序
├── +INSTALL.bat            # ├── Windows 右键菜单安装程序
├── +REMOVE.bat             # ├── Windows 右键菜单卸载程序
├── assets/                 # ├── Windows 图标与注册表模板
├── runtime/                # ├── Windows 需要的 MSYS2 运行时环境
│   └── ucrt64/opt/openssl/ # │   └── Windows 下 Openssl-GCM 安装位置
│                           # │
├── app/                    # ├── 核心脚本
│   ├── Main.sh             # │   ├── 主入口
│   ├── cipher/             # │   ├── 密码学相关封装
│   │   ├── Cipher.sh       # │   │   ├── 密码学实用工具
│   │   └── .../            # │   │   └── 某密码学算法的包装函数
│   ├── config/             # │   ├── 密钥等配置读写
│   ├── crypto/             # │   ├── 各加解密模式实现
│   │   └── <Mode>/         # │   │   └── 某个加解密模式封装结构的实现
│   │       ├── <Mode>.sh   # │   │       ├── 该模式的公共函数与临时文件清理
│   │       ├── Encrypt     # │   │       ├── 加密入口
│   │       └── Decrypt.sh  # │   │       └── 解密入口
│   └── util/               # │   └── 其他实用工具
│       ├── FileReader.sh   # │       ├── 文件读取工具
│       ├── FileStruct.sh   # │       ├── 文件结构处理工具（分拆/裁剪/组装）
│       └── FileChecker.sh  # │       └── 文件检查工具
├── ivs/                    # ├── 旧版（legacy）固定 IV
└── keys/                   # └── 密钥文件（64 位 HEX）
                            # 
..._Error.sh                # 对应部件的错误处理或警告文本
```

## 🛠️ 安装

此脚本仅在 Windows 上通过测试，且需要专用的 Openssl 以支持 CLI 中的 GCM 模式。本段落仅介绍 Windows 平台上的的安装步骤。  
> 💡 建议放置在**不含中文、空格或特殊字符**的路径，否则可能导致注册失败或使用异常。  

### 📥 安装依赖

**建议直接从 Releases 下载打包好的版本，无需额外安装依赖，注册右键菜单后即可使用。**  
- 🧰 MSYS2 运行时环境  
  - 从 [Github](https://github.com/msys2/msys2-installer) 下载并用 7z 解压。  
  - 安装到 `runtime` 目录下。  
  - runtime 文件夹中应该能看到 `msys2_shell.cmd`。  
- 📚 依赖的动态库  
  - 运行 msys2_shell.cmd，打开 MSYS2 终端。  
  - 使用 pacman 安装一下软件包：  
    `mingw-w64-ucrt-x86_64-brotli`  
    `mingw-w64-ucrt-x86_64-libstdc++`  
    `mingw-w64-ucrt-x86_64-libwinpthread`  
    `mingw-w64-ucrt-x86_64-zlib`  
    `mingw-w64-ucrt-x86_64-zstd`  
- ⚙️ OpenSSL-GCM
  - 从 [Github](https://github.com/hyplant/openssl-gcm) 下载并用 7z 解压。  
  - 安装到 `runtime/ucrt64/opt/openssl` 目录下。  
  - 必须使用经过修改的 OpenSSL，原版的 CLI 不支持 GCM 模式。  

### ▶️ 右键菜单集成

- **以管理员身份运行 `+INSTALL.bat`，将完成以下安装：**  
   - 注册新版格式 (`.sukisu`、`.sukim1`) 关联；  
   - 注册右键菜单，包含`加密` `解密` `设置密钥`子菜单；  
   - 在控制面板“程序和功能”中注册卸载信息。  
- **以管理员身份运行 `+REMOVE.bat`，可删除文件关联和右键菜单**。  

## 🚀 使用

Windows 平台直接调用 main.bat 即可。  

```Batch
:: 查看帮助
main Help
:: 打印版本号
main Version
:: 设置密钥（不带名称时打开交互式选择界面）
main SetKey
main SetKey default
:: 加密文件
main Encrypt skth  example.zip
main Encrypt encr2 example.txt
:: 解密文件
main Decrypt skth  example.sukisu
main Decrypt encr2 example.txt.encR
```

### 🏷️ 用户配置管理

- 用户配置目录为 `~/.config/HyEncSK`  
- 密钥文件位于 `~/.config/HyEncSK/keys/<名称>.txt`  
- 旧版偏移量位于 `~/.config/HyEncSK/ivs/<名称>.txt`  
- 当前使用的密钥名记录在 `~/.config/HyEncSK/key.txt`  
- Windows 下 `~` 为 `%USERPROFILE%`  

### 📛 安全提示

- ❌ `legacy` 由于使用固定偏移量，安全性很差，仅用于兼容旧版本。  
- ⚠️ `encr2` 基于文件名和大小派生密钥，因此建议不要使用此模式多次加密同名文件。  
- ⚠️ `fpt` 没有完整性校验，建议自行采取额外的验证措施。
- 🔒 请妥善保管密钥文件，密钥丢失将无法恢复加密数据。
> <big><big>⚠️ **再次重申** ⚠️</big></big>  
> **此脚本仅针对于文件传输过程中的安全，由于密钥以明文保存在本地，不能用于保护本地文件。**  
> <big>**此脚本尚处于实验性阶段，由于作者技术有限，可能存在的意外情况包括但不限于：加密后无法解密、清除临时文件时误删文件、出现指令注入。请谨慎使用！**</big>  

## 🌐 开源相关

### 🔗 相关项目

- [OpenSSL](https://github.com/openssl/openssl)：提供底层加密算法。  
- [MSYS2](https://github.com/msys2/MSYS2-packages)：提供 Windows 下的类 Unix 运行时。  
- [SukiSu Nova](https://git.zako.shirkneko.top:20004/shirkneko/SukiSU): 更安全的加密封装格式（skth、skm1）来源。  
- [FolkPatch](https://github.com/LyraVoid/FolkPatch/blob/main/app/src/main/java/me/bmax/apatch/ui/theme/FptContainer.kt): 更简易的无校验随机偏移格式（fpt）来源

### 📜 开源协议

我使用 **GPLv3** 开源协议，因为依赖项目中有使用 GPL 协议的组件。  
**且我不希望此项目被修改后闭源。**  
例外：`assets` 下的图标均修改自 [Iconify Google Material Icons](https://icon-sets.iconify.design/ic/)，遵循 Apache 2.0 协议。  

### 🤝 贡献者

暂无  
