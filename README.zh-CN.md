# tw-pearl-miner

[English](README.md) | **简体中文** | [繁體中文](README.zh-TW.md)　·　[最新版本 ↗](https://github.com/egg5233/tw-pearl-miner/releases/latest)　·　[💬 Discord 社区](https://discord.gg/J6NHCrwmx2)

**长期持续挖矿的开发者费用为 0.5%。** 挖矿程序启动时会显示此费率。每次启动后的前几分钟内会有一次收费时段。如果挖矿时间很短或经常重启，实际费率可能高于 0.5%。


## 预期算力 (挖矿程序显示值*) , rank 128

| 50 | TH/s | 40 | TH/s | 30 | TH/s | DC | TH/s |
|---|---|---|---|---|---|---|---|
| 5090 | 449.6@575w | 4090 | 356.9@450w | 3090 | TBD | A100 | 160.8@250w |
| 5080 | 235.1@360w | 4080S | 230.1@320w | 3080Ti | TBD | H100 | 668.1@700w |
| 5070Ti | 195.7@300w | 4080 | 215.6@320w | 3080 | TBD| B200 | 900@1000w |
| 5070 | 131.0@250w | 4070TS | 191.5@285w | 3070Ti | TBD | PRO6000 | TBD |
| 5060Ti | 99.6@180w | 4070Ti | 178.5@285w | 3070 | TBD |  |  |
| 5060 | 81.9@145w | 4070S | 161.4@220w | 3060Ti | TBD |  |  |
|  | | 4070 | 132.1@200w | 3060 | TBD |  |  |
|  | | 4060Ti | 79.6@165w |  |  |  |  |
|  |  | 4060 | 56.4@115w |  |  |  |  |

**这些数字是怎么测的**（40 系列为挖矿程序 v3.7.0，50 系与 DC 列为 v3.6.0）
- 表中数值是挖矿程序显示的算力，取预热后 5–15 分钟的平均值，未扣除开发者费用。矿池实际入账会随运气与难度波动。
- **条件：** 租用的云 GPU（多数为 vast.ai），未更改频率或功耗设置，每张卡使用其默认功耗墙（`@…w` 是该功耗墙，不是实测功耗），Linux 驱动 580–620。
- **取哪张卡：** 同型号测了多张时，表中取最低者；5090 取四张中的最高者。
- **每个型号测试的张数**（范围，TH/s）：5090 4 张（409.5–449.6）· 5080 1 · 5070Ti 1 · 5070 2（131.0–132.4）· 5060Ti 16GB 1 · 5060 2（81.9–84.4）· A100 1（PCIe，250 W）· H100 1（SXM，700 W）· 4090 2（356.9–359.9）· 4080S 2（230.1–232.2）· 4080 2（215.6–222.8）· 4070TS 2（191.5–195.3）· 4070Ti 1 · 4070S 1 · 4070 1（GDDR6X 版）。
- B200、4060Ti、4060：较早的数字，未重测。TBD = 尚未测试。

未列出的型号同样支持（Ampere 及更新，显存 ≥ 8 GB），
**RTX 20 系（Turing）** 自 **v2.0.3** 起支持 —— 例如 RTX 2080 Ti ~59 TH/s。（GTX 16 系无 Tensor Core，不支持。）

| 系统 | NVIDIA 驱动 | 下载 |
|---|---|---|
| **Windows** | ≥ 580.88 | [tw-pearl-miner-windows.zip](https://github.com/egg5233/tw-pearl-miner/releases/download/v3.7.4/tw-pearl-miner-windows.zip) |
| **Linux / HiveOS / MMPOS** | ≥ 580 | [tw-pearl-miner-3.7.4.tar.gz](https://github.com/egg5233/tw-pearl-miner/releases/download/v3.7.4/tw-pearl-miner-3.7.4.tar.gz) |
| **Linux / HiveOS / MMPOS**（旧驱动） | 570.26 – 579 | [tw-pearl-miner-3.7.4.c12.tar.gz](https://github.com/egg5233/tw-pearl-miner/releases/download/v3.7.4/tw-pearl-miner-3.7.4.c12.tar.gz) |

## 快速开始

**Linux / HiveOS**（在解压后的文件夹内）：
```
./pearl-gpu-miner --pool us.pearl.herominers.com:1200 --wallet YOUR_WALLET.worker
```

**Windows**（在解压后的文件夹内）：
```
pearl-gpu-miner.exe --pool us.pearl.herominers.com:1200 --wallet YOUR_WALLET.worker
```

把 YOUR_WALLET 换成你的 prl1... 收款地址；.worker = 矿机名。

### Windows
1. 下载并解压 `tw-pearl-miner-windows.zip`。
2. 编辑 `start.bat`，把 `WALLET` 设为你的 `prl1...` 地址、`POOL` 设为你的矿池地址 —— 或者直接运行它，按提示输入。
3. 双击 `start.bat`。

```bash
# 一行安装 —— 自动下载并解压
curl -fsSL https://github.com/egg5233/tw-pearl-miner/raw/main/install.sh | bash

# ……或手动：
wget https://github.com/egg5233/tw-pearl-miner/releases/download/v3.7.4/tw-pearl-miner-3.7.4.tar.gz          # 驱动低于 580 请改用 tw-pearl-miner-3.7.4.c12.tar.gz
tar -xzf tw-pearl-miner-3.7.4.tar.gz && cd tw-pearl-miner
nano start.sh          # 设置 WALLET=你的 prl1... 地址、POOL=你的矿池地址
bash start.sh          # 可选：bash start.sh <worker名称>
```

### HiveOS
在 HiveOS 中「添加自定义矿工」（Add Custom Miner），使用 [`hiveos/README.zh-CN.md`](hiveos/README.zh-CN.md) 里的安装 URL；飞行表需填 **Pool URL（必填，可含协议前缀）** 与 **钱包地址**，Extra config 为 `--` 参数写法（1.x 的 `CN2=1` / `POOL_TLS=0` 环境变量写法已废除，迁移说明见该文档）。完整说明见该文档。


<details>
<summary><b>全部选项与系统要求</b></summary>

**命令行**
```
pearl-gpu-miner --pool <矿池地址> --wallet <prl1...地址> [--worker <名称>] [--gpus 0,1]
```
- `--pool`（必填）：矿池地址，支持以下写法：
  - `host:port` —— **自动探测连接方式**（自 v2.0.2 起适用于任意矿池：启动时自动判断 TLS 或明文，无需手填协议；例：`hk.pearl.herominers.com:1200`）。
  - `stratum+ssl://host:port` —— TLS 加密并验证证书。
  - `stratum+tcp://host:port` —— 明文连接。
  - `stratum+ssl-insecure://host:port` —— TLS 加密但不验证证书（中继 / IP 直连用）。
- `--wallet`（必填）：你的收款地址。
- `--worker`（默认：机器名）：矿池上显示的矿机名。
- `--gpus`（默认：全部）：以逗号分隔的设备编号，例如 `0,1,2,3`。
- `--low-vram`（v2.0.2）：在所有显卡上强制低显存模式（释放约 8 GB 显存、速度不变；8–10 GB 显卡本就自动启用）。适合共享 GPU 的机器。
- `--no-tui`（v2.0.2）：使用经典单行输出。默认在交互终端中自动启用全屏界面（实时显示各卡算力、温度、份额与日志）；重定向 / 脚本 / HiveOS 环境自动回退单行模式。
- `--password <字符串>`（v2.0.8）：stratum 密码。在 **AlphaPool**（`*.alphapool.tech`）上通过密码字段锁定静态份额难度，例如 `--password 'x;d=65536'`；其他 Pearl 方言会忽略此参数。
- `--diff <N>`（v2.0.8）：`--password 'x;d=N'` 的便捷写法 —— 将 **AlphaPool** 静态难度锁定为 `N`（矿池最低 **20000**；`--diff 0` 或非数字会被拒绝）。建议高算力显卡使用，避免份额提交频率超过提交速度，例如 5090 → `--diff 131072`。
- `--pf`（v2.0.9）：将矿池标记为 **PearlFortune**。直连 PearlFortune 时会依主机名自动识别（例如 `--pool jp.pearlfortune.org:8888`）；仅当通过本地转发器连接（地址不是 pearlfortune 主机）时才需加上 `--pf`。

矿工会自动为你的显卡选择最佳矩阵形状，定期打印一行算力，持续挖矿直到你停止（Ctrl+C），并在矿池重启 / 网络抖动 / 连接卡死时**自动重连**。

**系统要求**
- **NVIDIA 显卡，Ampere 或更新**（RTX 30 / 40 / 50、A100、H100）。RTX 20 系（Turing，含 Tensor Core）自 v2.0.3 起支持；GTX 16xx（无 Tensor Core）及更早显卡不支持。
- **显存 ≥ 8 GB**。8 GB / 10 GB 显卡（如 3060 Ti / 3070 / 3080 10G / 4060 Ti 8G / 5060 Ti 8G）自 v2.0.1 起**自动启用低显存模式**，速度不打折；≥ 12 GB 显卡行为完全不变。显存确实不足时会显示清晰的中英文提示并跳过该卡。
- **NVIDIA 驱动 ≥ 580（Linux，`tw-pearl-miner-3.7.4.tar.gz`）/ ≥ 580.88（Windows，`tw-pearl-miner-windows.zip`）；Linux 驱动 570.26–579 请用 `tw-pearl-miner-3.7.4.c12.tar.gz`**。无需安装其他东西 —— CUDA 运行时已打包在内。
- 矿池连接方式（TLS / 明文）取决于你的 `--pool` 协议前缀（见上面命令行说明）。

> **驱动太旧？** 如果矿工一启动就退出并报 `cudaGetDeviceCount returned 0` 或 `pk_init failed`，说明驱动低于最低要求 —— 请**更新驱动**（这是驱动版本问题，不是显卡问题）。用 `nvidia-smi` 查看。

> **杀毒软件误报？** 部分杀毒软件（含 Windows Defender）可能将矿工误报为威胁 —— 这是小体积挖矿程序的常见误报；如被拦截请将矿工目录加入排除清单。

</details>

---
基于 Pearl Rust 矿工构建（私有源码仓库）。一个二进制，支持所有受支持的显卡。
