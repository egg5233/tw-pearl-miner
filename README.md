# tw-pearl-miner

**English** | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md)　·　[Latest release ↗](https://github.com/egg5233/tw-pearl-miner/releases/latest)　·　[💬 Discord](https://discord.gg/J6NHCrwmx2)

**The ongoing dev fee is 0.5%.** The miner shows this rate at startup. A fee window opens during the first few minutes of mining after each start. Very short sessions or frequent restarts can raise the effective fee above 0.5%.

## 4.0.0: FP8 (certificate v4)

- The miner switches from int8 to FP8 by itself when the pool sends certificate-v4 work: no restart, no setting.
  **Older releases cannot mine after the network switches** — update before it. The network decides when.
- FP8 runs on RTX 50 series and RTX PRO Blackwell cards, and on the B200 (Linux). Other cards say so in the log and
  wait for int8 work; the other cards go on.
- A B200 mines FP8 with 4 times the rows by default; `--fp8-rows 1` goes back to the normal size for a pool that
  refuses those shares.
- If a card hits a serious error while mining FP8, the miner restarts itself to get the cards back (every card
  pauses a few seconds). After 3 such restarts in an hour, if another card can go on mining FP8, the miner restarts
  once more with one card left out of FP8 and the count starts again; otherwise that card stops mining FP8. Restart the miner to try a card again, and check its cooling, power and clocks. On Windows, leave the miner
  window open.
- `--fp8-k 1024`: smaller FP8 shares, for a slow upload.
- Smaller shares (optional, for rigs with a slow upload). With `--fp8-operands repeat`, each of a card's two FP8
  matrices repeats its own random base row; each row is checked with the network's own rule before use, the card
  still computes every multiplication, and the same verification rules apply. Only the bytes sent shrink, and
  only at a pool that accepts compressed shares (median compressed proof field per share about 12 KB instead of
  about 356 KB at the test pool). Without the option the FP8 operands are fully random, as before; remove it if a
  pool refuses these shares. The FP8 start line includes "operands repeat" or "operands random".
- RTX 5090: a second kernel tier, used only when the open engine (4.1.1, below) is off. In that case a rig of only
  RTX 5090 cards, with no tier, kernel or shape option, measures both
  tiers on int8 work when it starts (about 7 minutes, the miner restarts itself two or three times). When the
  comparison completes, it keeps the new tier only if it is at least 1% faster than the default tier's average;
  `--kernel-tier rs` or `--kernel-tier tc` skips the measuring. If the miner cannot restart safely during the
  measuring, it stops measuring and keeps the tier it is on until its next restart. If a pool refuses the new tier's
  shares as invalid, the miner goes back to the default tier for the run: after one while it is measuring or when it
  stopped measuring on the new tier, after three in a row for a tier it measured and kept or one chosen with
  `--kernel-tier tc`.
- Fixed: blocks found in gateway (solo) mode were not accepted.

## 4.1.1: the open engine on RTX 50 cards

On RTX 50 GeForce cards (RTX 5090, 5080, 5070 Ti, 5070, 5060 Ti, 5060) the miner mines int8 with the open-source
engine pearl-open-miner (MIT licence; the licence text is LICENSE-pearl-open-miner in the download). The start lines
say so ("engine : open engine ..."). The engine needs NVIDIA driver 580 or newer: on an older driver the miner says
"the open engine does not run on this card (the driver reported an error)" and mines with its own kernel, which is
expected; update the driver to 580 or newer to use the engine. A card the engine cannot take for another reason
(another model, too little free memory, a failed start check) also mines with the miner's own kernel; the other cards
are not affected. If the engine fails while mining, or a pool keeps refusing its shares (three refused as invalid in a
row, or ten refusals of any kind other than stale or duplicate in a row, with no accepted share between), the miner
restarts itself once and every card uses its own kernel until you start it again. `--open-engine off` always uses the
miner's own kernel; so do `--kernel-tier`, `--k`, `--shape` and `--mode b`. FP8 work and gateway (solo) mode always
use the miner's own kernel.

## Expected hashrate (*miner-displayed *default oc/pl *tested on random vast gpu) RANK 128

| 50 | TH/s | 40 | TH/s | 30 | TH/s | DC | TH/s |
|---|---|---|---|---|---|---|---|
| 5090 | 456.8@575w | 4090 | 356.9@450w | 3090 | TBD | A100 | 160.8@250w |
| 5080 | 238.8@360w | 4080S | 230.1@320w | 3080Ti | TBD | H100 | 668.1@700w |
| 5070Ti | 199.4@300w | 4080 | 215.6@320w | 3080 | TBD| B200 | 1314.6@1000w |
| 5070 | 134.9@180w | 4070TS | 191.5@285w | 3070Ti | TBD | PRO6000 | TBD |
| 5060Ti | 99.6@180w | 4070Ti | 178.5@285w | 3070 | TBD |  |  |
| 5060 | 82.6@145w | 4070S | 161.4@220w | 3060Ti | TBD |  |  |
|  | | 4070 | 132.1@200w | 3060 | TBD |  |  |
|  | | 4060Ti | 79.6@165w |  |  |  |  |
|  |  | 4060 | 56.4@115w |  |  |  |  |

**How these numbers were measured** (50-series column: the open engine of v4.1.1, except the 5060Ti, which is v3.6.0; 40-series column: v3.7.0; DC column: v3.6.0, B200 v4.0.0)
- The table shows the miner’s displayed hashrate before the dev fee, averaged over 5–15 minutes after warm-up (new 50-series figures: next line). Pool credit varies with luck and difficulty.
- **New 50-series figures:** int8 work from a local test pool, test builds of the v4.1 line with the same GPU mining code as v4.1.1; the average of two runs of about 5 minutes per card, the first 2 minutes of each run left out (second 5060: two runs of 2.5 minutes).
- **Conditions:** rented cloud GPUs (mostly vast.ai), no clock or power settings changed by us, each card at its default power limit except the 5070 (the `@…w` value is that limit, not the measured draw), Linux drivers 580–620.
- **Which card:** where several cards of a model were tested, the cell shows the lowest.
- **5070:** the host had set this card’s limit to 180 W (default 250 W). The open engine has not been measured at 250 W; v3.6.0 gave 131.0 there.
- **5060Ti:** still the v3.6.0 figure. The two cards tested with the open engine stayed at lower clocks (2520 and 2287 MHz, against 2737 MHz for the v3.6.0 card) and gave 92.7 and 84.0, 1.2% and 1.1% more than the miner’s own kernel on the same card.
- **Cards tested per model** (range, TH/s): 5090 1 · 5080 1 · 5070Ti 1 · 5070 1 · 5060Ti 16GB 1 · 5060 2 (82.6–84.5) · A100 1 (PCIe, 250 W) · H100 1 (SXM, 700 W) · 4090 2 (356.9–359.9) · 4080S 2 (230.1–232.2) · 4080 2 (215.6–222.8) · 4070TS 2 (191.5–195.3) · 4070Ti 1 · 4070S 1 · 4070 1 (GDDR6X board).
- B200: int8, v4.0.0, 3 minutes on one card with a local test pool. 4060Ti and 4060: earlier figures, not re-measured. TBD = not measured yet.


## Download
(https://github.com/egg5233/tw-pearl-miner/releases/)

## Quick start

**Linux / HiveOS** 
```
./pearl-gpu-miner --pool us.pearl.herominers.com:1200 --wallet YOUR_WALLET.worker
```

**Windows** (in the extracted folder):
```
pearl-gpu-miner.exe --pool us.pearl.herominers.com:1200 --wallet YOUR_WALLET.worker
```

Replace YOUR_WALLET with your prl1... payout address; the .worker part is just your rig name.

### Windows
1. Download and extract `tw-pearl-miner-windows.zip`.
2. Edit `start.bat`: set `WALLET` (your `prl1...` address) and `POOL` (your mining pool) — or just run it and type them when asked.
3. Double-click `start.bat`.

###Linux
```
curl -fsSL https://github.com/egg5233/tw-pearl-miner/raw/main/install.sh | bash
```


### HiveOS
Add a Custom Miner with the installation URL from [`hiveos/README.md`](hiveos/README.md). The flight sheet needs a **Pool URL (required, scheme prefix supported)** and your **wallet**; Extra config now takes `--` style arguments . Full instructions there.


<details>
<summary><b>All options &amp; requirements</b></summary>

**Command line**
```
pearl-gpu-miner --pool <pool> --wallet <prl1...address> [--worker <name>] [--gpus 0,1]
```
- `--pool` (required): your mining pool. Accepted forms:
  - `host:port` — **transport auto-detected** (since v2.0.2 this works for ANY pool: the miner probes TLS vs plaintext at startup, no scheme needed; e.g. `hk.pearl.herominers.com:1200`).
  - `stratum+ssl://host:port` — TLS with certificate verification.
  - `stratum+tcp://host:port` — plaintext.
  - `stratum+ssl-insecure://host:port` — TLS without certificate verification (relays / direct-IP connections).
- `--wallet` (required): your payout address.
- `--worker` (default: machine name): rig name shown on the pool.
- `--gpus` (default: all): comma-separated device ids, e.g. `0,1,2,3`.
- `--no-tui` (v2.0.2): use the classic single-line output. A full-screen UI (live per-card hashrate, temps, shares and a log panel) is enabled automatically in an interactive terminal; redirected / scripted / HiveOS environments fall back to line mode automatically.
- `--password <string>` (v2.0.8): stratum password. On **AlphaPool** (`*.alphapool.tech`) this pins static share difficulty via the password field, e.g. `--password 'x;d=65536'`. Other Pearl dialects ignore it.
- `--diff <N>` (v2.0.8): convenience for `--password 'x;d=N'` — pin **AlphaPool** static difficulty to `N` (pool minimum **20000**; `--diff 0` or any non-numeric value is rejected). Recommended on fast cards so the share rate doesn't outrun submission, e.g. a 5090 → `--diff 131072`.
- `--open-engine <on|off>` (v4.1.1): int8 on RTX 50 cards: `on` (default) uses the open engine pearl-open-miner; `off` uses the miner's own kernel.
- On Linux, run the miner directly. Do not launch it through an LD_PRELOAD wrapper (for example `stdbuf`, used to line-buffer output); the miner exits at startup in that case. If you need line-by-line logs, use a method that does not rely on LD_PRELOAD.

The miner auto-picks the best matrix shape for your card, prints a periodic hashrate line, mines until you stop it (Ctrl+C), and **auto-reconnects** through pool restarts / network blips / stalled links.

**Requirements**
- **NVIDIA GPU, Ampere or newer** (RTX 30 / 40 / 50, A100, H100). RTX 20-series (Turing, tensor-core) supported since v2.0.3; GTX 16xx (no tensor cores) and pre-Turing not supported.
- **≥ 8 GB VRAM.** 8 GB / 10 GB cards (e.g. 3060 Ti / 3070 / 3080 10G / 4060 Ti 8G / 5060 Ti 8G) **automatically use the low-VRAM mode** since v2.0.1 — no speed penalty; ≥ 12 GB cards are completely unchanged. If VRAM is genuinely insufficient, the miner shows a clear bilingual message and skips the card.
- **NVIDIA driver ≥ 580 (Linux, `tw-pearl-miner-4.1.1.tar.gz`) / ≥ 580.88 (Windows, `tw-pearl-miner-windows.zip`); drivers 570.26–579 on Linux use `tw-pearl-miner-4.1.1.c12.tar.gz`.** Nothing else to install — the CUDA runtime ships in the bundle.
- The pool connection transport (TLS / plaintext) follows your `--pool` scheme prefix (see the command line above).

> **Driver too old?** If the miner exits immediately with `cudaGetDeviceCount returned 0` or `pk_init failed`, your driver is below the minimum — **update the driver** (a driver-version issue, not a GPU problem). Check with `nvidia-smi`.

> **Antivirus false positive?** Some antivirus products (including Windows Defender) may falsely flag the miner — a common false positive for small mining binaries; add the miner folder to your exclusions if it gets quarantined.

</details>

---
Built from the Pearl Rust miner (private source repo). One binary, every supported GPU.
