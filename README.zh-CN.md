# tw-pearl-miner

[English](README.md) | **简体中文** | [繁體中文](README.zh-TW.md)　·　[最新版本 ↗](https://github.com/egg5233/tw-pearl-miner/releases/latest)　·　[💬 Discord 社区](https://discord.gg/J6NHCrwmx2)

**长期持续挖矿的开发者费用为 0.5%。** 挖矿程序启动时会显示此费率。每次启动后的前几分钟内会有一次收费时段。如果挖矿时间很短或经常重启，实际费率可能高于 0.5%。


## 4.0.0：FP8（证书 v4）

- 矿池开始下发证书 v4 工作时，挖矿程序会自动由 int8 改挖 FP8，无需重新启动或更改设置。
  **网络切换后旧版本将无法挖矿**，请在切换前更新。切换时间由 Pearl 网络决定。
- FP8 支持的显卡：RTX 50 系列与 RTX PRO Blackwell 显卡，以及 Linux 上的 B200。其他显卡会在日志中说明并等待 int8 工作，其余显卡照常挖矿。
- B200 默认以 4 倍行数挖 FP8；若矿池拒绝此提交，请加上 `--fp8-rows 1` 改回原本大小。
- 显卡在 FP8 挖矿中发生严重错误时，挖矿程序会自行重新启动以恢复显卡（所有显卡暂停数秒）。一小时内重新启动 3 次后，若还有其他显卡能继续挖 FP8，挖矿程序会再重新启动一次并将一张卡暂停 FP8，计数重新开始；否则该卡暂停 FP8。重新启动挖矿程序即可再试，并请检查该卡的散热、供电与频率。Windows 请保持窗口打开。
- `--fp8-k 1024`：FP8 提交较小，适合上传带宽较慢的矿机。
- 较小的提交（可选，适合上传带宽较慢的矿机）：加上 `--fp8-operands repeat` 后，每张显卡的两个 FP8 运算矩阵各以自己的一行随机基准数值重复组成；每一行在使用前先用网络本身的规则检查，显卡仍完整计算每一次乘法，并适用相同的验证规则。只有发送的数据变小，且只在接受压缩提交的矿池上变小（测试矿池上每份压缩后的证明字段中位数约 12 KB，未开启时约 356 KB）。未加此选项时 FP8 运算数据完全随机，与原来相同；如果矿池拒绝这些提交请移除此选项。FP8 启动信息会显示「operands repeat」或「operands random」。
- RTX 5090：新增第二种核心，仅在未使用开源引擎（4.1.1，见下节）时适用。此时，全部为 RTX 5090、且未指定核心或形状选项的矿机，会在挖 int8 工作时于启动后测量两种核心（约 7 分钟，矿工程序会自行重新启动两到三次）。测量完成时，新核心须比默认核心的平均快至少 1% 才会采用；指定 `--kernel-tier rs` 或 `--kernel-tier tc` 可跳过测量。若测量中无法安全地重新启动，会停止测量并保留当前的核心直到下次重新启动。若矿池将新核心的份额判为无效，挖矿程序会在本次运行改回默认核心：测量中或停止测量时仍在新核心者，一次即改回；测量后采用或以 `--kernel-tier tc` 指定者，连续三次才改回。
- 修复：gateway（solo）模式找到的区块之前无法被接受。

## 4.1.1：RTX 50 系列的开源引擎

RTX 50 系列 GeForce 显卡（RTX 5090、5080、5070 Ti、5070、5060 Ti、5060）以开源引擎 pearl-open-miner（MIT 许可；许可条款为下载文件中的 LICENSE-pearl-open-miner）挖 int8，启动信息会显示「engine : open engine ...」。此引擎需要 NVIDIA 驱动 580 或更新版本：驱动较旧时，矿工程序会显示「the open engine does not run on this card (the driver reported an error)」并以本身的内核挖矿，这是正常情况；将驱动更新至 580 或更新版本即可使用此引擎。因其他原因无法使用引擎的显卡（其他型号、可用显存不足、启动检查失败）也会以矿工程序本身的内核挖矿，其余显卡不受影响。如果引擎在挖矿中出错，或矿池连续拒绝它的提交（连续 3 次被判为无效，或连续 10 次被拒且不是过期或重复，中间没有被接受的提交），矿工程序会自行重新启动一次，并在您再次启动前让所有显卡使用本身的内核。`--open-engine off` 一律使用矿工程序本身的内核；指定 `--kernel-tier`（`ada` 除外，它只影响 RTX 40 与 RTX 30 显卡）、`--k`、`--shape` 或 `--mode b` 时亦同。FP8 工作与 gateway（solo）模式一律使用矿工程序本身的内核。

## 预期算力 (挖矿程序显示值*) , rank 128

| 50 | TH/s | 40 | TH/s | 30 | TH/s | DC | TH/s |
|---|---|---|---|---|---|---|---|
| 5090 | 456.8@575w | 4090 | 356.9@450w | 3090 | 140.7@350w | A100 | 160.8@250w |
| 5080 | 238.8@360w | 4080S | 230.1@320w | 3080Ti | 141.9@350w | H100 | 668.1@700w |
| 5070Ti | 199.4@300w | 4080 | 215.6@320w | 3080 | TBD| B200 | 1314.6@1000w |
| 5070 | 134.9@180w | 4070TS | 191.5@285w | 3070Ti | TBD | PRO6000 | TBD |
| 5060Ti | 99.6@180w | 4070Ti | 178.5@285w | 3070 | 87.0@220w |  |  |
| 5060 | 82.6@145w | 4070S | 161.4@220w | 3060Ti | 74.4@220w |  |  |
|  | | 4070 | 132.1@200w | 3060 | TBD |  |  |
|  | | 4060Ti | 79.6@165w |  |  |  |  |
|  |  | 4060 | 56.4@115w |  |  |  |  |

**这些数字是怎么测的**（50 系列为 v4.1.1 的开源引擎，但 5060Ti 为 v3.6.0；40 系列为 v3.7.0；30 系列的 3090 与 3080Ti 为 v3.7.2，3070 与 3060Ti 为 v3.7.3；DC 列为 v3.6.0，B200 为 v4.0.0）
- 表中数值是挖矿程序显示的算力，取预热后 5–15 分钟的平均值（50 系的新数字见下一行），未扣除开发者费用。矿池实际入账会随运气与难度波动。
- **50 系的新数字：** 使用本地测试矿池的 int8 工作，以 v4.1 系列的测试版测得，GPU 挖矿代码与 v4.1.1 相同；每张卡跑两次、每次约 5 分钟，各去掉前 2 分钟后取平均（第二张 5060 为两次、每次 2.5 分钟）。
- **条件：** 租用的云 GPU（多数为 vast.ai），我们未更改频率或功耗设置，除 5070 外每张卡使用其默认功耗墙（`@…w` 是该功耗墙，不是实测功耗），Linux 驱动 580–620。
- **30 系的数字：** 在矿池上挖矿测得，每张卡预热后 5 至 24 分钟，使用 Linux 的 CUDA 13.1 安装包（驱动 580 或更新）。`.c12` 安装包没有这些卡的较快内核。3080、3070Ti 与 3060 也不使用此内核，尚未测试。
- **3070 与 3060Ti：** 不同板卡的默认功耗墙不同。3070 的数字来自 220 W 的卡；另一张默认 240 W 的 LHR 卡为 92.2。3060Ti 的数字来自 LHR 卡。
- **取哪张卡：** 同型号测了多张时，表中取最低者。
- **5070：** 主机已将这张卡的功耗墙设为 180 W（默认 250 W）。开源引擎尚未在 250 W 下测过；v3.6.0 在 250 W 为 131.0。
- **5060Ti：** 仍是 v3.6.0 的数字。用开源引擎测的两张卡频率较低（2520 与 2287 MHz，v3.6.0 那张为 2737 MHz），测得 92.7 与 84.0，比同一张卡上矿工程序本身的内核高 1.2% 与 1.1%。
- **每个型号测试的张数**（范围，TH/s）：5090 1 张 · 5080 1 · 5070Ti 1 · 5070 1 · 5060Ti 16GB 1 · 5060 2（82.6–84.5）· A100 1（PCIe，250 W）· H100 1（SXM，700 W）· 4090 2（356.9–359.9）· 4080S 2（230.1–232.2）· 4080 2（215.6–222.8）· 4070TS 2（191.5–195.3）· 4070Ti 1 · 4070S 1 · 4070 1（GDDR6X 版）· 3090 3（140.7–146.2）· 3080Ti 2（141.9–142.6）· 3070 2（87.0–92.2）· 3060Ti 1。
- B200：int8，v4.0.0，一张卡、本地测试矿池、3 分钟。4060Ti、4060：较早的数字，未重测。TBD = 尚未测试。

未列出的型号同样支持（Ampere 及更新，显存 ≥ 8 GB），
**RTX 20 系（Turing）** 自 **v2.0.3** 起支持 —— 例如 RTX 2080 Ti ~59 TH/s。（GTX 16 系无 Tensor Core，不支持。）

| 系统 | NVIDIA 驱动 | 下载 |
|---|---|---|
| **Windows** | ≥ 580.88 | [tw-pearl-miner-windows.zip](https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-windows.zip) |
| **Linux / HiveOS / MMPOS** | ≥ 580 | [tw-pearl-miner-4.1.3.tar.gz](https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-4.1.3.tar.gz) |
| **Linux / HiveOS / MMPOS**（旧驱动） | 570.26 – 579 | [tw-pearl-miner-4.1.3.c12.tar.gz](https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-4.1.3.c12.tar.gz) |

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
wget https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-4.1.3.tar.gz          # 驱动低于 580 请改用 tw-pearl-miner-4.1.3.c12.tar.gz
tar -xzf tw-pearl-miner-4.1.3.tar.gz && cd tw-pearl-miner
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
- `--open-engine <on|off>`（v4.1.1）：int8 于 RTX 50 系列：`on`（默认）使用开源引擎 pearl-open-miner；`off` 使用矿工程序本身的内核。
- Linux 上请直接运行矿工程序，不要通过 LD_PRELOAD 包装工具启动（例如用来逐行缓冲输出的 `stdbuf`）；这类方式会使程序在启动时立即退出。如需逐行输出日志，请改用不依赖 LD_PRELOAD 的方法。
- `--pf`（v2.0.9）：将矿池标记为 **PearlFortune**。直连 PearlFortune 时会依主机名自动识别（例如 `--pool jp.pearlfortune.org:8888`）；仅当通过本地转发器连接（地址不是 pearlfortune 主机）时才需加上 `--pf`。

矿工会自动为你的显卡选择最佳矩阵形状，定期打印一行算力，持续挖矿直到你停止（Ctrl+C），并在矿池重启 / 网络抖动 / 连接卡死时**自动重连**。

**系统要求**
- **NVIDIA 显卡，Ampere 或更新**（RTX 30 / 40 / 50、A100、H100）。RTX 20 系（Turing，含 Tensor Core）自 v2.0.3 起支持；GTX 16xx（无 Tensor Core）及更早显卡不支持。
- **显存 ≥ 8 GB**。8 GB / 10 GB 显卡（如 3060 Ti / 3070 / 3080 10G / 4060 Ti 8G / 5060 Ti 8G）自 v2.0.1 起**自动启用低显存模式**，速度不打折；≥ 12 GB 显卡行为完全不变。显存确实不足时会显示清晰的中英文提示并跳过该卡。
- **NVIDIA 驱动 ≥ 580（Linux，`tw-pearl-miner-4.1.3.tar.gz`）/ ≥ 580.88（Windows，`tw-pearl-miner-windows.zip`）；Linux 驱动 570.26–579 请用 `tw-pearl-miner-4.1.3.c12.tar.gz`**。无需安装其他东西 —— CUDA 运行时已打包在内。
- 矿池连接方式（TLS / 明文）取决于你的 `--pool` 协议前缀（见上面命令行说明）。

> **驱动太旧？** 如果矿工一启动就退出并报 `cudaGetDeviceCount returned 0` 或 `pk_init failed`，说明驱动低于最低要求 —— 请**更新驱动**（这是驱动版本问题，不是显卡问题）。用 `nvidia-smi` 查看。

> **杀毒软件误报？** 部分杀毒软件（含 Windows Defender）可能将矿工误报为威胁 —— 这是小体积挖矿程序的常见误报；如被拦截请将矿工目录加入排除清单。

</details>

---
基于 Pearl Rust 矿工构建（私有源码仓库）。一个二进制，支持所有受支持的显卡。
