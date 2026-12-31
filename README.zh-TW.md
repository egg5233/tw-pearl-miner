# tw-pearl-miner

[English](README.md) | [简体中文](README.zh-CN.md) | **繁體中文**　·　[最新版本 ↗](https://github.com/egg5233/tw-pearl-miner/releases/latest)　·　[💬 Discord 社群](https://discord.gg/J6NHCrwmx2)

**長期持續挖礦的開發者費用為 0.5%。** 挖礦程式啟動時會顯示此費率。每次啟動後的前幾分鐘內會有一次收費時段。若只挖很短的時間或經常重啟，實際費率可能高於 0.5%。

## 4.0.0：FP8（憑證 v4）

- 礦池開始派發憑證 v4 工作時，礦工程式會自動由 int8 改挖 FP8，無需重新啟動或更改設定。
  **網路切換後舊版本將無法挖礦**，請在切換前更新。切換時間由 Pearl 網路決定。
- FP8 支援的顯卡：RTX 50 系列與 RTX PRO Blackwell 顯卡，以及 Linux 上的 B200。其他顯卡會在記錄中說明並等待 int8 工作，其餘顯卡照常挖礦。
- B200 預設以 4 倍列數挖 FP8；若礦池拒絕此提交，請加上 `--fp8-rows 1` 改回原本大小。
- 顯卡在 FP8 挖礦中發生嚴重錯誤時，礦工程式會自行重新啟動以恢復顯卡（所有顯卡暫停數秒）。一小時內重新啟動 3 次後，若還有其他顯卡能繼續挖 FP8，礦工程式會再重新啟動一次並將一張卡暫停 FP8，計數重新開始；否則該卡暫停 FP8。重新啟動礦工程式即可再試，並請檢查該卡的散熱、供電與時脈。Windows 請保持視窗開啟。
- `--fp8-k 1024`：FP8 提交較小，適合上傳頻寬較慢的礦機。
- 較小的提交（選用，適合上傳頻寬較慢的礦機）：加上 `--fp8-operands repeat` 後，每張顯卡的兩個 FP8 運算矩陣各以自己的一列隨機基準數值重複組成；每一列在使用前先以網路本身的規則檢查，顯卡仍完整計算每一次乘法，並適用相同的驗證規則。只有傳送的資料變小，且只在接受壓縮提交的礦池上變小（測試礦池上每份壓縮後的證明欄位中位數約 12 KB，未開啟時約 356 KB）。未加此選項時 FP8 運算資料完全隨機，與原本相同；若礦池拒絕這些提交請移除此選項。FP8 啟動訊息會顯示「operands repeat」或「operands random」。
- RTX 5090：新增第二種核心，僅在未使用開源引擎（4.1.1，見下節）時適用。此時，全部為 RTX 5090、且未指定核心或形狀選項的礦機，會在挖 int8 工作時於啟動後量測兩種核心（約 7 分鐘，礦工程式會自行重新啟動兩到三次）。量測完成時，新核心須比預設核心的平均快至少 1% 才會採用；指定 `--kernel-tier rs` 或 `--kernel-tier tc` 可略過量測。若量測中無法安全地重新啟動，會停止量測並保留目前的核心直到下次重新啟動。若礦池將新核心的份額判為無效，礦工程式會在本次執行改回預設核心：量測中或停止量測時仍在新核心者，一次即改回；量測後採用或以 `--kernel-tier tc` 指定者，連續三次才改回。
- 修正：gateway（solo）模式找到的區塊之前無法被接受。

## 4.1.1：RTX 50 系列的開源引擎

RTX 50 系列 GeForce 顯卡（RTX 5090、5080、5070 Ti、5070、5060 Ti、5060）以開源引擎 pearl-open-miner（MIT 授權；授權條款為下載檔中的 LICENSE-pearl-open-miner）挖 int8，啟動訊息會顯示「engine : open engine ...」。此引擎需要 NVIDIA 驅動 580 或更新版本：驅動較舊時，礦工程式會顯示「the open engine does not run on this card (the driver reported an error)」並以本身的核心挖礦，這是正常情況；將驅動更新至 580 或更新版本即可使用此引擎。因其他原因無法使用引擎的顯卡（其他型號、可用顯示記憶體不足、啟動檢查失敗）也會以礦工程式本身的核心挖礦，其餘顯卡不受影響。若引擎在挖礦中出錯，或礦池連續拒絕它的提交（連續 3 次被判為無效，或連續 10 次被拒且不是過期或重複，中間沒有被接受的提交），礦工程式會自行重新啟動一次，並在您再次啟動前讓所有顯卡使用本身的核心。`--open-engine off` 一律使用礦工程式本身的核心；指定 `--kernel-tier`（`ada` 除外，它只影響 RTX 40 與 RTX 30 顯卡）、`--k`、`--shape` 或 `--mode b` 時亦同。FP8 工作與 gateway（solo）模式一律使用礦工程式本身的核心。

## 預期算力 (挖礦程式顯示值) rank 128

每張卡在挖礦程式**自動選擇**形狀下的大致 Pearl 算力（**預設頻率**）。功耗牆 / 超頻可再加幾個百分點；**實際數值依礦池 / 難度而異**，也因主機與散熱不同。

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

**這些數字是怎麼測的**（50 系欄為 v4.1.1 的開源引擎，但 5060Ti 為 v3.6.0；40 系欄為 v3.7.0；30 系欄的 3090 與 3080Ti 為 v3.7.2，3070 與 3060Ti 為 v3.7.3；DC 欄為 v3.6.0，B200 為 v4.0.0）
- 表中數值是挖礦程式顯示的算力，取暖機後 5–15 分鐘的平均值（50 系的新數字見下一行），未扣除開發者費用。礦池實際入帳會隨運氣與難度波動。
- **50 系的新數字：** 使用本機測試礦池的 int8 工作，以 v4.1 系列的測試版測得，GPU 挖礦程式碼與 v4.1.1 相同；每張卡跑兩次、每次約 5 分鐘，各去掉前 2 分鐘後取平均（第二張 5060 為兩次、每次 2.5 分鐘）。
- **條件：** 租用的雲端 GPU（多數為 vast.ai），我們未更改頻率或功耗設定，除 5070 外每張卡使用其預設功耗牆（`@…w` 是該功耗牆，不是實測功耗），Linux 驅動 580–620。
- **30 系的數字：** 在礦池上挖礦測得，每張卡暖機後 5 至 24 分鐘，使用 Linux 的 CUDA 13.1 套件（驅動 580 或更新）。`.c12` 套件沒有這些卡的較快核心。3080、3070Ti 與 3060 也不使用此核心，尚未測試。
- **3070 與 3060Ti：** 不同板卡的預設功耗牆不同。3070 的數字來自 220 W 的卡；另一張預設 240 W 的 LHR 卡為 92.2。3060Ti 的數字來自 LHR 卡。
- **取哪張卡：** 同型號測了多張時，表中取最低者。
- **5070：** 主機已將這張卡的功耗牆設為 180 W（預設 250 W）。開源引擎尚未在 250 W 下測過；v3.6.0 在 250 W 為 131.0。
- **5060Ti：** 仍是 v3.6.0 的數字。用開源引擎測的兩張卡頻率較低（2520 與 2287 MHz，v3.6.0 那張為 2737 MHz），測得 92.7 與 84.0，比同一張卡上礦工程式本身的核心高 1.2% 與 1.1%。
- **每個型號測試的張數**（範圍，TH/s）：5090 1 張 · 5080 1 · 5070Ti 1 · 5070 1 · 5060Ti 16GB 1 · 5060 2（82.6–84.5）· A100 1（PCIe，250 W）· H100 1（SXM，700 W）· 4090 2（356.9–359.9）· 4080S 2（230.1–232.2）· 4080 2（215.6–222.8）· 4070TS 2（191.5–195.3）· 4070Ti 1 · 4070S 1 · 4070 1（GDDR6X 版）· 3090 3（140.7–146.2）· 3080Ti 2（141.9–142.6）· 3070 2（87.0–92.2）· 3060Ti 1。
- B200：int8，v4.0.0，一張卡、本機測試礦池、3 分鐘。4060Ti、4060：較早的數字，未重測。TBD = 尚未測試。

未列出的型號同樣支援（Ampere 及更新，顯示記憶體 ≥ 8 GB），數值後續補充。資料中心卡的數值是 **SXM** 版本 —— **PCIe** 版本會略低一些。
**RTX 20 系（Turing）** 自 **v2.0.3** 起支援 —— 例如 RTX 2080 Ti ~59 TH/s。（GTX 16 系無 Tensor Core，不支援。）

| 系統 | NVIDIA 驅動 | 下載 |
|---|---|---|
| **Windows** | ≥ 580.88 | [tw-pearl-miner-windows.zip](https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-windows.zip) |
| **Linux / HiveOS / MMPOS** | ≥ 580 | [tw-pearl-miner-4.1.3.tar.gz](https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-4.1.3.tar.gz) |
| **Linux / HiveOS / MMPOS**（舊驅動） | 570.26 – 579 | [tw-pearl-miner-4.1.3.c12.tar.gz](https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-4.1.3.c12.tar.gz) |

## 快速開始

**只想挖礦？填入你的錢包地址，複製對應你系統的那一行，執行即可：**

**Linux / HiveOS**（在解壓後的資料夾內）：
```
./pearl-gpu-miner --pool us.pearl.herominers.com:1200 --wallet YOUR_WALLET.worker
```

**Windows**（在解壓後的資料夾內）：
```
pearl-gpu-miner.exe --pool us.pearl.herominers.com:1200 --wallet YOUR_WALLET.worker
```

把 YOUR_WALLET 換成你的 prl1... 收款地址；.worker 只是你的礦機名。

### Windows
1. 下載並解壓縮 `tw-pearl-miner-windows.zip`。
2. 編輯 `start.bat`，把 `WALLET` 設成你的 `prl1...` 位址、`POOL` 設成你的礦池位址 —— 或直接執行它，依提示輸入。
3. 按兩下 `start.bat`。

```bash
# 一行安裝 —— 自動下載並解壓縮
curl -fsSL https://github.com/egg5233/tw-pearl-miner/raw/main/install.sh | bash

# ……或手動：
wget https://github.com/egg5233/tw-pearl-miner/releases/download/v4.1.3/tw-pearl-miner-4.1.3.tar.gz          # 驅動低於 580 請改用 tw-pearl-miner-4.1.3.c12.tar.gz
tar -xzf tw-pearl-miner-4.1.3.tar.gz && cd tw-pearl-miner
nano start.sh          # 設定 WALLET=你的 prl1... 位址、POOL=你的礦池位址
bash start.sh          # 選用：bash start.sh <worker名稱>
```

### HiveOS
在 HiveOS 中「新增自訂礦工」（Add Custom Miner），使用 [`hiveos/README.zh-TW.md`](hiveos/README.zh-TW.md) 裡的安裝 URL；flight sheet 需填 **Pool URL（必填，可含協定前綴）** 與 **錢包位址**，Extra config 為 `--` 參數寫法（1.x 的 `CN2=1` / `POOL_TLS=0` 環境變數寫法已廢除，遷移說明見該文件）。完整說明見該文件。


<details>
<summary><b>全部選項與系統需求</b></summary>

**指令列**
```
pearl-gpu-miner --pool <礦池位址> --wallet <prl1...位址> [--worker <名稱>] [--gpus 0,1]
```
- `--pool`（必填）：礦池位址，支援以下寫法：
  - `host:port` —— **自動偵測連線方式**（自 v2.0.2 起適用於任意礦池：啟動時自動判斷 TLS 或明文，無需手填協定；例：`hk.pearl.herominers.com:1200`）。
  - `stratum+ssl://host:port` —— TLS 加密並驗證憑證。
  - `stratum+tcp://host:port` —— 明文連線。
  - `stratum+ssl-insecure://host:port` —— TLS 加密但不驗證憑證（中繼 / IP 直連用）。
- `--wallet`（必填）：你的收款位址。
- `--worker`（預設：機器名稱）：礦池上顯示的礦機名稱。
- `--gpus`（預設：全部）：以逗號分隔的裝置編號，例如 `0,1,2,3`。
- `--low-vram`（v2.0.2）：在所有顯示卡上強制低顯示記憶體模式（釋放約 8 GB 顯示記憶體、速度不變；8–10 GB 顯示卡本就自動啟用）。適合共享 GPU 的機器。
- `--no-tui`（v2.0.2）：使用經典單行輸出。預設在互動終端中自動啟用全螢幕介面（即時顯示各卡算力、溫度、份額與日誌）；重新導向 / 指令稿 / HiveOS 環境自動回退單行模式。
- `--password <字串>`（v2.0.8）：stratum 密碼。在 **AlphaPool**（`*.alphapool.tech`）上透過密碼欄位鎖定靜態份額難度，例如 `--password 'x;d=65536'`；其他 Pearl 方言會忽略此參數。
- `--diff <N>`（v2.0.8）：`--password 'x;d=N'` 的便捷寫法 —— 將 **AlphaPool** 靜態難度鎖定為 `N`（礦池最低 **20000**；`--diff 0` 或非數字會被拒絕）。建議高算力顯卡使用，避免份額提交頻率超過提交速度，例如 5090 → `--diff 131072`。
- `--open-engine <on|off>`（v4.1.1）：int8 於 RTX 50 系列：`on`（預設）使用開源引擎 pearl-open-miner；`off` 使用礦工程式本身的核心。
- Linux 上請直接執行礦工程式，不要透過 LD_PRELOAD 包裝工具啟動（例如用來逐行緩衝輸出的 `stdbuf`）；這類方式會使程式在啟動時立即結束。若需要逐行輸出紀錄，請改用不依賴 LD_PRELOAD 的方法。
- `--pf`（v2.0.9）：將礦池標記為 **PearlFortune**。直連 PearlFortune 時會依主機名自動辨識（例如 `--pool jp.pearlfortune.org:8888`）；僅當透過本地轉發器連線（位址不是 pearlfortune 主機）時才需加上 `--pf`。

挖礦程式會自動為你的顯示卡選擇最佳矩陣形狀，定期印出一行算力，持續挖礦直到你停止（Ctrl+C），並在礦池重啟 / 網路抖動 / 連線卡死時**自動重連**。

**系統需求**
- **NVIDIA 顯示卡，Ampere 或更新**（RTX 30 / 40 / 50、A100、H100）。RTX 20 系（Turing，含 Tensor Core）自 v2.0.3 起支援；GTX 16xx（無 Tensor Core）及更早顯示卡不支援。
- **顯示記憶體 ≥ 8 GB**。8 GB / 10 GB 顯示卡（如 3060 Ti / 3070 / 3080 10G / 4060 Ti 8G / 5060 Ti 8G）自 v2.0.1 起**自動啟用低顯示記憶體模式**，速度不打折；≥ 12 GB 顯示卡行為完全不變。顯示記憶體確實不足時會顯示清晰的中英文提示並跳過該卡。
- **NVIDIA 驅動程式 ≥ 580（Linux，`tw-pearl-miner-4.1.3.tar.gz`）/ ≥ 580.88（Windows，`tw-pearl-miner-windows.zip`）；Linux 驅動 570.26–579 請用 `tw-pearl-miner-4.1.3.c12.tar.gz`**。不需要安裝其他東西 —— CUDA 執行階段已打包在內。
- 礦池連線方式（TLS / 明文）取決於你的 `--pool` 協定前綴（見上面指令列說明）。

> **驅動程式太舊？** 如果挖礦程式一啟動就退出並回報 `cudaGetDeviceCount returned 0` 或 `pk_init failed`，表示驅動低於最低需求 —— 請**更新驅動程式**（這是驅動版本問題，不是顯示卡問題）。用 `nvidia-smi` 查看。

> **防毒軟體誤報？** 部分防毒軟體（含 Windows Defender）可能將挖礦程式誤報為威脅 —— 這是小體積挖礦程式的常見誤報；如被攔截請將挖礦程式目錄加入排除清單。

</details>

---
基於 Pearl Rust 挖礦程式建置（私有原始碼倉庫）。一個二進位，支援所有受支援的顯示卡。
