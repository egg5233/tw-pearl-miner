# tw-pearl-miner 在 HiveOS 上

[English](README.md) | **简体中文** | [繁體中文](README.zh-TW.md)

Pearl GPU 矿工的 HiveOS **自定义矿工（Custom Miner）** 安装包。支持任何 Ampere 及更新的
NVIDIA 显卡（RTX 30/40/50、A100、H100）。

> **2.0.0 变更：** **不再内置矿池** —— 你需要在 **Pool URL** 字段填写自己的矿池（必填）；
> **Extra config arguments** 现在是矿工的 **命令行参数**（如 `--gpus 0,1`），不再是环境变量。
> 详见下方 *从 1.x 升级*。

## 快速开始 —— 导入飞行表（JSON）

不想手动配置？先添加一个 **PRL 钱包**（Wallets → 填入你的 `prl1...` 地址），然后把下面的飞行表 JSON
导入 HiveOS（**飞行表 Flight Sheets** → 导入 / 粘贴）。它已经配好了自定义矿工、安装 URL、算法和矿池 ——
你只需确认钱包，并按需修改矿池即可。

```json
{
    "isFavorite": false,
    "items": [
        {
            "coin": "PRL",
            "dpool_ssl": false,
            "miner": "custom",
            "miner_alt": "tw-pearl-miner",
            "miner_config": {
                "algo": "pearlhash",
                "install_url": "https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.2/tw-pearl-miner-4.1.2.tar.gz",
                "miner": "tw-pearl-miner",
                "pass": "x",
                "template": "%WAL%.%WORKER_NAME%",
                "url": "hk.pearl.herominers.com:1200"
            },
            "pool_geo": [],
            "pool_ssl": false,
            "wal_id": 0
        }
    ]
}
```

- **`wal_id`** 指向你的 HiveOS 钱包（`0` = 你的第一个 PRL 钱包）；`%WAL%` 展开为该收款地址，
  `%WORKER_NAME%` 展开为矿机名。
- **`url`** 是矿池 —— 示例用的是 herominers 香港（`hk.pearl.herominers.com:1200`）。请改成你自己的矿池；
  若要用 TLS 或其它传输方式，按下方 *Pool URL* 说明加上 scheme。
- **`install_url`** 锁定在 **v4.1.2** —— 有新版本时改成最新的 release 标签。

想手动配置？按下面的步骤操作即可。

## 安装

1. 在 HiveOS 中打开你的矿机 → **飞行表（Flight Sheets）** → 新建一个飞行表（或先到 **钱包 Wallets**）。
2. **添加自定义矿工**（飞行表 → Miner → `+` → *Setup Miner Config* → **Custom**）：
   - **矿工名称（Miner name）：** `tw-pearl-miner`
   - **安装 URL（Installation URL）：**
     ```
     https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.2/tw-pearl-miner-4.1.2.tar.gz
     ```
     （也可用 `https://github.com/egg5233/tw-pearl-miner/releases/latest/download/tw-pearl-miner-4.1.2.tar.gz`）
   - **哈希算法（Hash algorithm）：** `pearl`（自由文本 —— 仅供参考）
3. 填写飞行表字段：
   | 字段 | 值 |
   |-------|-------|
   | **Wallet and worker template** | 你的 `prl1...` 收款地址（或 `prl1....%WORKER_NAME%`；带 `.worker` 后缀时该后缀作为矿机名） |
   | **Pool URL** | **必填** —— 你的矿池 `host:port`，或带传输协议前缀（见下方） |
   | **Pass** | `x` |
   | **Extra config arguments** | *（可选）* 额外的矿工 **命令行参数**，例如 `--gpus 0,1`（见下方 *额外参数*）。**不是**环境变量。 |
4. 把飞行表应用到矿机。HiveOS 会下载安装包到 `/hive/miners/custom/tw-pearl-miner/` 并开始挖矿。

![HiveOS 飞行表设置参考](hive_setting.png)

*HiveOS 飞行表设置参考 —— Custom configuration 示例：矿工名、安装 URL、钱包模板、
**Pool URL**（例如 `stratum+ssl://hk.pearl.herominers.com:1200`）、Pass=`x`、
Extra config arguments 为命令行参数（例如 `--gpus 0,1`）。*

矿机名会自动取自 rig；算力（TH/s）与接受/拒绝份额会显示在 HiveOS 面板上。

## Pool URL（必填 —— 协议前缀决定连接方式）

Pool URL 会**原样**传给矿工，URL 的协议前缀决定如何连接：

| Pool URL | 连接方式 |
|----------|----------|
| `host:port`（裸地址） | 内置**预设**矿池（herominers / kryptex / luckypool） |
| `stratum+ssl://host:port` | TLS（校验证书） |
| `stratum+tcp://host:port` | 明文 TCP |
| `stratum+ssl-insecure://host:port` | TLS 但不校验证书（例如中继 / 自签名前端，如 `stratum+ssl-insecure://<ip>:1200`） |

非预设矿池需要带明确的协议前缀。例如：`stratum+ssl://hk.pearl.herominers.com:1200`。

## 额外参数 = 命令行参数

**Extra config arguments** 里填的内容会原样追加到矿工命令行（SRBMiner 风格），多个参数用空格或换行
分隔。例如：
- `--gpus 0,1` —— 只在 0 号和 1 号显卡上挖矿
- `--no-tui` —— 关闭全屏 TUI（HiveOS 本就无头运行，写日志时会自动关闭，一般无需手动设置）

## 从 1.x 升级

- **Pool URL 现在必填。** 1.x 使用内置矿池、此字段留空。请填写你的矿池 `host:port`（非预设矿池要带
  协议前缀）。若留空，矿工不会启动，日志会提示你填写。
- **Extra config 现在是命令行参数，不是环境变量。** 旧的 `POOL_TLS=0`、`CN2=1`、`PEARL_CN2=N`、
  `POOL_HOST=`、`NO_CPU=` 这类写法已**移除**，填入后会在日志里被拒绝并给出迁移提示。传输方式改用
  Pool URL 的协议前缀（例如用 `stratum+tcp://` 代替 `POOL_TLS=0`），其它需求请用真正的 `--参数`。

## 疑难排解：“[net] a required TLS connection cannot be made”

矿工没有坏，也不是矿池拒绝您。矿工需要能建立对外的 **TLS**（加密）连接，而这台机器或网络挡住了它。
此时您的矿池可能仍然连得上（例如使用明文连接）。连接恢复前矿工会暂停挖矿，恢复后会**自动继续**，通常在一分半钟左右。
暂停状态会被记住，所以**重启或重装都没有用**，请先修好连接。

信息最后的 `Reason:` 会指出该检查哪里：

| Reason | 检查方法 |
|--------|----------|
| system clock is probably wrong（系统时间可能不对） | `date -u` 必须是正确的 UTC 时间。不对时运行 `timedatectl set-ntp true`，等一分钟再确认，然后运行 `hwclock -w` |
| a server name could not be looked up（DNS 查询失败） | `cat /etc/resolv.conf`；不要用有过滤功能的 DNS（AdGuard、Pi-hole、家长控制），改用 `1.1.1.1` 或 `8.8.8.8` 试试 |
| TLS is cut on the way / no answer / refused（TLS 被切断、没有应答、被拒绝） | 路由器的防火墙、安全防护或流量过滤、VPN、运营商：请允许矿机的**所有对外 TCP 连接**，不要只开放矿池的端口 |
| a working connection was cut（已建立的连接被切断） | 如果反复出现：路由器、VPN 或线路会切断长时间的连接 |
| the certificate is not a trusted one（证书不受信任） | 有代理、路由器或杀毒软件在检查加密流量：请对这台矿机关闭该功能 |
| the connection through your proxy failed（代理连接失败） | `--proxy` 指定的代理必须允许所有目的地 |

**最快的判断方法：** 让矿机改用手机热点两三分钟。如果恢复挖矿，问题就在原来的网络。

如果您的矿池支持 TLS，可以在矿机上这样测试（请填入您自己矿池的主机和端口）：
```
echo | timeout 10 openssl s_client -connect <矿池主机>:<端口> -servername <矿池主机> 2>&1 | grep -E "Verify return code|errno|error"
```
显示 `Verify return code: 0 (ok)` 代表到该服务器的 TLS 正常；没有输出或显示错误，代表 TLS 被挡，或该端口不支持 TLS。

还是无法解决？请把以下命令的输出发给我们：
```
date -u; grep -E "^\[pool\]|\[net\]" /var/log/miner/tw-pearl-miner/tw-pearl-miner.log
```

## 安装包内容
```
tw-pearl-miner/
  pearl-gpu-miner       矿工二进制（fat：sm_80/86/89/90/120a + PTX）
  libcudart.so.13       CUDA 运行库
  h-manifest.conf       矿工元数据（CUSTOM_VERSION=4.1.2）
  h-config.sh           从飞行表生成运行参数
  h-run.sh              启动矿工
  h-stats.sh            向 HiveOS 上报算力/份额
```

## 说明
- **显卡支持：** Ampere 或更新（需要 SM80 int8 张量核心）。不支持 Ampere 之前的显卡（GTX 10xx / RTX 20xx）。
- **驱动：** **≥ 580.65**（Linux）—— 支持 CUDA 13 的驱动。可在 HiveOS 网页端升级（矿机 → ⋮ →
  *Upgrade* / NVIDIA driver）或在 Hive Shell 里运行 `nvidia-driver-update`。如果日志出现
  `cudaGetDeviceCount returned 0` / `pk_init failed`，说明驱动**太旧** —— `nvidia-smi` 必须显示
  “CUDA Version: 13.0” 或更高。
- **卡在 570–580 驱动（上不了 CUDA 13）？** 改用 **CUDA-12.8** 版安装包 —— 可在驱动
  ≥ 570.26 上运行（内置 `libcudart.so.12`），但不含 3.6.0 的 RTX 50 系列新核心：
  ```
  https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.2/tw-pearl-miner-4.1.2.c12.tar.gz
  ```
- **算力单位：** 矿工的指标是 TH/s；HiveOS 按比例显示（`total khs` 字段 = `TH/s × 1e9`）。
