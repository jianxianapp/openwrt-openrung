# OpenRung 设备兼容性与安装器全量检测审计

> 审计对象：仓库当前默认分支 `main`、正式 Release `openrung-x86_64-universal-v1.1.0`、当前安装器与构建工作流。
>
> 本文区分“存在构建产物”“构建目标可识别”和“实体设备已验证”。三者不是同一概念。本文不把未验证的设备型号列为兼容设备。

## 1. 审计结论

- 当前正式版 Release 存在 x86_64、ARM IPK/APK 资产以及对应校验文件。
- x86_64 SDK 矩阵明确使用 OpenWrt SDK 的 `x86/64` target（subtarget 为 `64`），不是对所有 x86_64 设备逐型号构建。
- ARM IPK 工作流按 OpenWrt package ABI/Go 指令集基线构建；ARM APK 工作流按官方 armsr SDK target 构建。
- LuCI 包的控制信息使用 `Architecture: all`；客户端核心包按具体 CPU/package ABI 构建。不能用 LuCI 包的 `all` 推断客户端核心包通用。
- 当前安装器能采集 CPU、固件标识/版本、ABI 和包管理器等部分信息，并在安装前校验 SHA256；但它**没有完整强制匹配** `release.target`、`release.target_subtarget`、`board_name` 和 `model` 的正式兼容清单。此前保留的 `OPENRUNG_FIRMWARE` 手动覆盖识别路径已从 main 分支安装器移除；固件身份现在只能由设备实际系统信息判断。
- 因此，当前 v1.1.0 仍不能被描述为“所有维度严格匹配后才安装”。未知 board/model 并未被统一作为拒绝条件。要实现用户要求的严格模式，仍需同步改造安装器、生成可信兼容性清单，并对每个构建目标执行测试。
- ARM IPK 与 ARM APK 工作流的发布步骤目前均指向旧标签 `openrung-x86_64-universal-v1.0.0`；当前 v1.1.0 Release 中虽然能看到 ARM 资产，但工作流后续重跑/新增资产存在发布到旧标签的风险。

## 2. 设备检测维度与当前实现状态

| 检测维度 | 设备侧可读取信息 | 当前安装器状态 | 严格模式要求 |
|---|---|---|---|
| 固件品牌 | `/etc/openwrt_release`、`/etc/os-release` 的 ID/DISTRIB_ID | 已读取部分字段并参与识别 | 使用明确固件 ID 白名单；不能仅凭描述或 ID_LIKE 猜测 |
| 固件版本 | `DISTRIB_RELEASE`、`VERSION_ID` | 已参与部分包选择 | 精确版本/明确版本范围匹配 |
| CPU 架构 | `uname -m` | 已检测 | 与包 ABI 交叉核对 |
| 软件包 ABI | `opkg print-architecture` 或 `apk --print-arch` | 部分检测 | 必须精确匹配客户端包的 Architecture |
| OpenWrt target | `ubus call system board` 中的 `release.target` | 未作为所有目标的强制条件 | 必须匹配构建清单 |
| OpenWrt subtarget | `release.target` 的 target/subtarget 信息 | 未作为强制条件 | 必须匹配构建清单 |
| Board Name | `board_name`、`/tmp/sysinfo/board_name` | 可读取/拼入识别文本，但未强制精确匹配 | 必须命中明确白名单；缺失则停止 |
| Model | `model`、`/tmp/sysinfo/model` | 未作为强制条件 | 必须命中明确白名单；缺失则停止 |
| 包管理器 | `command -v apk/opkg` | 已检测 | 只能唯一识别一个受支持的包管理器 |
| 包格式 | APK/IPK 文件后缀及包内容 | 有选择与校验逻辑 | apk 只配 APK，opkg 只配 IPK；不允许跨格式 |
| 发布资产 | 正式 Release 资产列表 | 已查询/按名称选择 | 每个 manifest 条目必须对应实际存在的资产 |
| SHA256 | Release 校验文件 | 安装前执行包摘要校验 | 同时验证兼容清单来源，再验证每个包的摘要 |

### 推荐设备侧完整检测命令

以下命令只读取信息，不安装或修改系统：

```sh
echo '===== Firmware release ====='
cat /etc/openwrt_release 2>/dev/null || true
echo '===== OS release ====='
cat /etc/os-release 2>/dev/null || true
echo '===== CPU ====='
uname -a
uname -m
echo '===== Board / Model ====='
ubus call system board 2>/dev/null || true
cat /tmp/sysinfo/board_name 2>/dev/null || true
cat /tmp/sysinfo/model 2>/dev/null || true
echo '===== Package manager ====='
command -v apk || true
command -v opkg || true
echo '===== APK ABI ====='
apk --print-arch 2>/dev/null || true
echo '===== OPKG ABI ====='
opkg print-architecture 2>/dev/null || true
echo '===== Release package metadata ====='
cat /etc/apk/arch 2>/dev/null || true
```

如果 `ubus`、board_name/model 或 ABI 信息缺失，严格模式应停止安装并输出缺失字段，而不是把未知值当成通配符。

## 3. 当前正式版构建矩阵

### x86_64

当前 `.github/workflows/build-x86_64-sdk-matrix.yml` 的 SDK 矩阵包含：

| 固件 | SDK 版本 | SDK target/subtarget | 包格式 | 客户端包架构 |
|---|---:|---|---|---|
| OpenWrt | 25.12-SNAPSHOT | x86/64 | APK | x86_64 |
| OpenWrt | 25.12.6 | x86/64 | APK | x86_64 |
| OpenWrt | 24.10.8 | x86/64 | IPK | x86_64 |
| ImmortalWrt | 25.12.2 | x86/64 | APK | x86_64 |
| OpenWrt | 23.05.6 | x86/64 | IPK | x86_64 |

正式版 Release 还包含 LEDE、iStoreOS、KWRT、X-WRT 等命名资产。这些资产应以各自的构建来源、包控制信息及 Release 校验文件核对；资产文件名本身不能证明具体 board/model 均已通过设备测试。

### ARM IPK

当前 `.github/workflows/build-arm.yml` 包含以下客户端 package ABI 构建项：

- ARM64：`aarch64_generic`、`aarch64_armv8-a`、`aarch64_cortex-a53`、`aarch64_cortex-a72`、`aarch64_cortex-a76`。
- ARMv7：`arm_cortex-a5`、`arm_cortex-a5_neon-vfpv4`、`arm_cortex-a7`、`arm_cortex-a7_neon-vfpv4`、`arm_cortex-a8_vfpv3`、`arm_cortex-a9` 及其列出的 VFP/NEON 变体、`arm_cortex-a15_neon-vfpv4`。
- ARMv6：`arm_arm1176jzf-s_vfp`、`arm_mpcore_vfp`。
- ARMv5：`arm_arm926ej-s`、`arm_xscale`。

这表示有对应 ABI 的构建配置/Release 文件，不代表每个 ABI 已在真实路由器上逐型号验证。最终以该 Release 中的实际客户端文件和 `ARM-SHA256SUMS` 为准。

### ARM APK

当前 `.github/workflows/build-arm-apk.yml` 使用 OpenWrt 25.12.6 官方 SDK，覆盖：

- ARM64：SDK target `armsr/armv8`，客户端 package ABI `aarch64_generic`。
- ARMv7：SDK target `armsr/armv7`，客户端 package ABI `arm_cortex-a15_neon-vfpv4`。

ARM APK 只覆盖上述明确目标；不能据此声称其他 ARM APK ABI 已构建。

## 4. 包格式与校验规则

| 设备包管理器 | 应安装的格式 | 必须满足 |
|---|---|---|
| `apk` | `.apk` | APK ABI 与客户端包架构匹配 |
| `opkg` | `.ipk` | opkg 声明的 ABI 与客户端包 Architecture 匹配 |

- `luci-app-openrung` 的包架构为 `all`，但其依赖的客户端核心包仍必须匹配设备 ABI。
- 先下载并验证校验清单，再校验每个实际安装的文件；任何文件缺失或摘要不匹配都应停止。
- 不得使用 `--force-architecture`、`--force-depends`，不得把 APK 改名为 IPK 或反向操作。
- Release API 中的 asset digest 可用于审计发布资产；安装器本身仍需要安全可信的清单来源，不能只相信同一下载源里未经验证的清单。

## 5. 已发现的构建/发布流程问题

1. `.github/workflows/build-arm.yml` 的发布步骤使用 `openrung-x86_64-universal-v1.0.0`。
2. `.github/workflows/build-arm-apk.yml` 的发布步骤也使用 `openrung-x86_64-universal-v1.0.0`。
3. 当前推荐安装命令固定下载 v1.1.0；后续 ARM 构建如果继续发布到 v1.0.0，安装器和新构建产物可能不在同一个 Release。
4. 当前安装器仍没有强制校验 target/subtarget/board_name/model 的完整兼容清单，故说明不能宣称这些维度已完成严格匹配。
5. 已修复 ARM IPK 与 ARM APK 工作流的发布标签：统一从 v1.0.0 改为当前正式版 v1.1.0，避免 ARM 构建资产写入旧 Release。
5. x86_64 SDK 矩阵说明的是 SDK target/subtarget 和包 ABI，不是每个物理设备的 board/model 白名单。

## 6. 严格模式完成标准（后续代码变更必须满足）

- 构建流程为每个正式发布包生成机器可读的兼容性记录，至少包含固件 ID、固件版本、CPU 架构、包 ABI、target、subtarget、board_name、model、包管理器、包格式、客户端资产、LuCI 资产及各自 SHA256。
- Release 兼容性清单应有可信来源验证；不允许下载一份清单后无条件信任它。
- 安装器采集设备信息并逐字段匹配；任何必需字段缺失、未知或不一致都 fail closed。
- 删除通过环境变量伪造固件身份的绕过路径；手动选择只能缩小已验证目标范围，不能覆盖真实设备检测。
- 安装前确认 Release 正式、资产存在、格式匹配、ABI 匹配、SHA256 全部通过。
- 缺少构建项时输出具体缺失维度，例如：`firmware=... version=... arch=... abi=... target=... subtarget=... board=... model=... manager=... format=...`。
- 在真实设备上完成安装、服务启动、LuCI 页面和基本网络功能测试后，才能将对应设备组合标记为“设备验证通过”。

## 7. 当前可用命令与说明入口

当前 v1.1.0 一键安装入口（仅限现有安装器实际支持范围；不代表严格多维度匹配已完成）：

```sh
rm -f /tmp/openrung-install.sh
wget -O /tmp/openrung-install.sh https://github.com/mengxianbo/openwrt-openrung/releases/download/openrung-x86_64-universal-v1.1.0/install.sh
chmod 755 /tmp/openrung-install.sh
sh /tmp/openrung-install.sh
```

- 完整中文安装/升级/卸载说明：`七固件安装使用说明.md`
- 项目首页：`README.md`
- 当前正式版： https://github.com/mengxianbo/openwrt-openrung/releases/tag/openrung-x86_64-universal-v1.1.0
