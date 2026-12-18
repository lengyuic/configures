# 在新 Mac 上安裝鼠鬚管配置

這套配置使用朙月拼音，預設繁體中文、英文半角標點、系統原生主題、橫排候選，每頁 7 個。詞庫和 Lua 腳本已隨倉庫附上，無需另外安裝 Python 或下載詞庫。

## 1. 安裝鼠鬚管

從 [Squirrel 官方發行頁](https://github.com/rime/squirrel/releases/latest) 下載適用於 macOS 的安裝包，完成安裝後登出並重新登入。在「系統設定 → 鍵盤 → 文字輸入 → 編輯」按「＋」，搜尋「鼠鬚管」或 Squirrel，加入並切換至該輸入法。

## 2. 安裝配置

開啟終端機，執行以下指令。若 macOS 提示安裝 Git 命令列工具，請先完成安裝再重試。私人倉庫需要有讀取權限的 GitHub 帳號。

```bash
git clone https://github.com/lengyuic/configures.git "$HOME/configures" &&
  bash "$HOME/configures/Rime/install.sh"
```

腳本會將 `Rime/config/` 複製到 `~/Library/Rime/`。若已有配置，會先完整備份到終端機顯示的 `~/Library/Rime-backup-XXXXXXXX/Rime`，再覆蓋同名檔案（包括自訂短語）。其他檔案和個人學習詞庫會保留。若目標為符號連結，請自行合併到同步目錄。

## 3. 重新部署並驗證

點選選單列的鼠鬚管圖示，選「重新部署」。首次編譯大型詞庫需要一些時間。完成後按 Control + 反引號（或 F4）打開方案選單，選「朙月拼音」，切到「中」後試打以下內容。

| 輸入 | 預期候選或操作 |
| --- | --- |
| `wangluo`、`github`、`xguang` | 網絡、GitHub、X光 |
| `v(12+3)*4`、`v123.45` | 60、中文數字及金額大寫 |
| `rq`、`sj`、`xq`、`nl` | 日期、時間、星期、農曆 |
| `v20261217`、`uuid` | 指定日期及農曆、隨機 UUID |
| `umumu`、`U1F600`、`xiao` | 拆字「林」、😀、含表情的候選 |
| `vsx`、`vjt` | 數學符號、箭頭 |
| `sdxx`、`shhf` | 收到，謝謝！、稍後回覆 |

單按左或右 Shift 切換「中／英」。若正在輸入拼音，會先送出原始字母。若只有普通拼音候選，先確認選用朙月拼音，並檢查 `~/Library/Rime/build/luna_ice.table.bin` 是否已產生。若只有快捷功能失效，請確認安裝的是含 Lua 外掛的鼠鬚管。

## 更新與還原

使用上面的預設路徑安裝後，可執行以下指令同步倉庫，再從選單重新部署。若曾直接修改本機配置，先將要保留的變更合併到倉庫。

```bash
git -C "$HOME/configures" pull --ff-only &&
  bash "$HOME/configures/Rime/install.sh"
```

如需還原，先切到其他輸入法，在 Finder 按 Command + Shift + G 前往 `~/Library`，將當前的 `Rime` 資料夾改名留存，再把安裝時顯示的備份目錄內的 `Rime` 複製回 `~/Library/`，切回鼠鬚管並重新部署。完整還原會回到備份當時的學習紀錄。

## 檔案與來源

- `config/default.custom.yaml`、`squirrel.custom.yaml`、`luna_pinyin.custom.yaml` 控制按鍵、外觀和輸入方案。自訂短語在 `config/custom_phrase.txt`，欄位以 Tab 分隔。
- `luna_ice.dict.yaml` 匯入鼠鬚管內建的朙月拼音，並合併經 OpenCC 轉為繁體的 [霧凇拼音](https://github.com/iDvel/rime-ice) 字表、基礎、擴展、騰訊及補充詞庫。英文與混合詞取自同一專案，另補 Docker 拼法。
- `lua/` 包含本地快捷功能及取自霧凇的農曆、Emoji 和[拆字資料](https://github.com/mirtlecn/rime_radical_pinyin)。上游授權見 [GPLv3](config/rime-ice-LICENSE.txt)。詞庫是快照，更新倉庫才會取得倉庫中較新的版本。
- 不含個人學習詞庫、裝置識別資料或編譯快取。請勿直接把整個 `~/Library/Rime` 提交到 Git。分享前也請檢查自訂短語是否含私人資訊。
