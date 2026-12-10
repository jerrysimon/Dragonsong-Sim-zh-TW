# 絕龍詩模擬器 v1.2.1 台灣繁中版

1. 將 ZIP 內的檔案解壓縮到同一個資料夾。
2. 執行 dsr-sim.exe。首次啟動時，遊戲會進入 P6 雙龍，從第 1 次龍息開始。三項預設依序為攻略三角、Tuufless 黑找黑白找白、中文攻略固定式。從 v1.2.0 升級會沿用你選好的關卡與打法。
3. 展開場標選單，選「TW_龍詩場標」。這組使用 MapID 788，沿用原模擬器的座標換算。原有預設及自訂欄位仍可使用。

介面涵蓋原版五個練習入口、操作與打法設定、場標匯入，以及主要讀條、減益和失誤提示。台服譯名以 ff14_translation_glossary.md 為主要依據。NAUR、LPDU 和 Aeros 保留為打法名稱。已使用 Windows 原版執行檔進行無視窗測試，涵蓋五個入口、繁中字型、讀條、場標匯入和第 20 格內建場標。

原版：https://github.com/WCGH/Dragonsong-Sim/releases/tag/v1.1
共用專案來源：https://github.com/WCGH/Waju-Sims
繁中介面原始碼：taiwan_chinese.gd、taiwan_chinese_strings.gd、override.cfg。
Noto Sans CJK TC 授權見 NotoSans-LICENSE.txt。

## 移動敵方施法介面

按住 **Alt**（若有改鍵，請按「移動介面」綁定的按鍵），即使敵人沒有施法，也會顯示編輯框。用滑鼠左鍵拖曳「目標施法條」移動目前選定目標的大讀條，或拖曳「敵方施法列表」一起移動多名敵人的小讀條。游標停在框上時，滾動滾輪可以調整該框的大小。

兩個框各自記住位置與大小，切換關卡或重新開啟程式後仍會保留。要恢復整套介面的預設配置，可按住「移動介面」鍵並點選「重置介面」。


## P6 邪念之炎 · Tuufless（黑找黑、白找白）

「P6－雙龍」的「邪念之炎分散」預設為「Tuufless（黑找黑、白找白）」。將「練習起點」切到「邪念之炎」即可直接練習。已出頭標後才切換至其他打法時，請重開這段練習以立即套用。

以黑龍在左、白龍在右來看，六個位置依序是 **黑1｜黑2｜黑3｜黑4｜白1｜白2**。燃燒之翼時，四名黑點在中線窄帶兩側交錯分散；燃燒之尾時，全隊到同一個安全半場，並維持相同的黑白順序。

| 站位 | 玩家與頭標 |
| --- | --- |
| 黑1～黑4 | 各一名復仇之炎玩家，依序為攻擊1～4。黑1最靠黑龍。 |
| 白1 | 同歸於盡之炎玩家（禁止1）與無點玩家（鎖鏈1），在靠場中處分攤。 |
| 白2 | 同歸於盡之炎玩家（禁止2）與無點玩家（鎖鏈2），在靠白龍處分攤。 |

自動標記與手動標記都使用這組同號配對。選「無」會隱藏頭標。角色與編號每次隨機分配。

站位參考 [Tuufless 的 Wroth Flames 圖解](https://ffxiv.tuufless.com/elemental/dsr/06_double_dragons/#wroth-flames) 與[繁中攻略〈邪念之炎〉](https://docs.google.com/document/d/1FH0xTnmol0Wy0WSsEBME0BKs2lUShaWKKgcCXAXmS7w/edit#heading=h.9jbhmen6l273)。


## P6 冰火線

在「P6－雙龍」開啟「打法設定」。

| 選項 | 打法 | 站位 |
| --- | --- | --- |
| 第 1 次龍息 | 攻略三角（補師、D4 固定） | 左下 H1／D1、中間 D4／D3、右下 H2／D2。冰火各一的組合直接就位；若兩組各自同色，由該兩組的機動 DPS 互換。 |
| 第 2 次龍息 | 固定式（中文攻略） | H1 正北、D4 東北靠外、D2 東北靠內；H2 正南、D3 西南靠外、D1 西南靠內。單亮時 MT 西北、ST 東南，由暗嘴龍的坦單吃。雙亮時雙坦到場中分攤。 |

第一次例如 H1／D1 都是冰線、D4／D3 都是火線，D1 與 D3 交換，H1 和 D4 留在原地。第二次固定式六名非坦的站點都與線色無關；線色決定要留下哪個狀態銜接後面的俯衝。

要直接練習，可在「練習起點」選第 1 或第 2 次龍息。通關使用原版的吐息與坦克命中判定。原版固定式假設隊伍使用減傷，略過拉線距離檢查。原有「北 5 南 1（NA/EU）」使用 H1 南。

圖解見[中文攻略第一次](https://docs.google.com/document/d/1FH0xTnmol0Wy0WSsEBME0BKs2lUShaWKKgcCXAXmS7w/edit#heading=h.4wgjy6ixofoj)、[中文攻略第二次](https://docs.google.com/document/d/1FH0xTnmol0Wy0WSsEBME0BKs2lUShaWKKgcCXAXmS7w/edit#heading=h.zf4uljvdzfga)及 [Tuufless 第一次冰火線](https://ffxiv.tuufless.com/elemental/dsr/06_double_dragons/#wyrmsbreath-1)。
