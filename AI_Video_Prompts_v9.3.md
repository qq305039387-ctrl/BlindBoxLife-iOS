# 盲盒契约 v9.3 · 方案 B 透明通道动态视频制作指南

## 1. 文件命名与自动化流程
将生成的 **纯绿幕（#00FF00）固定机位 `.mp4` 视频** 放入本工程根目录的 `RawVideos/` 文件夹中，推送到 GitHub 后，`macos-15-intel` 构建机会自动执行：
1. `ffmpeg` 绿幕抠像 + 去绿边（`colorkey + despill`）；
2. 转码为 iOS 原生硬件解码的 **HEVC with Alpha (`.mov`)**；
3. 自动打包进 `BlindBoxLife-iOS-v9.3.ipa`，App 启动后自动识别并无缝双轨循环播放。

### 标准命名对照表
| 角色 | 待机循环（必选） | 摸头/祈福（可选） | 欢呼/转圈（可选） |
| :--- | :--- | :--- | :--- |
| 财神爷 | `caishen_idle.mp4` | `caishen_poke.mp4` | `caishen_celebrate.mp4` |
| 幸运女神 | `fortuna_idle.mp4` | `fortuna_poke.mp4` | `fortuna_celebrate.mp4` |
| 月老 | `yuelao_idle.mp4` | `yuelao_poke.mp4` | `yuelao_celebrate.mp4` |
| 天官挡煞 | `tianguan_idle.mp4` | `tianguan_poke.mp4` | `tianguan_celebrate.mp4` |
| 小橘 | `xiaoju_idle.mp4` | `xiaoju_poke.mp4` | `xiaoju_celebrate.mp4` |
| 阿星 | `axing_idle.mp4` | `axing_poke.mp4` | `axing_celebrate.mp4` |
| 招福大黄（中华田园犬） | `wangcai_idle.mp4` | `wangcai_poke.mp4` | `wangcai_celebrate.mp4` |
| 锦鲤狸花（中华狸花猫） | `mibao_idle.mp4` | `mibao_poke.mp4` | `mibao_celebrate.mp4` |

---

## 2. 可灵 / 即梦 / Seedance 首尾帧闭环提示词模板
> **关键设置**：将角色透明底图垫上纯绿幕 `#00FF00`，在图生视频工具中**同时上传为首帧和尾帧**，时长选 3~5 秒，开启固定机位（Static Camera）。

* **财神爷 · 待机 (`caishen_idle`)**：
  `Static camera, solid pure green screen background #00FF00. The cute realistic Caishen gently breathes, blinks naturally with a warm smile, his silk beard sways softly, and the brushed gold ingot in his hands catches subtle warm light. Seamless loop returning to exact starting pose.`
* **财神爷 · 祈福 (`caishen_poke`)**：
  `Static camera, solid pure green screen background #00FF00. Caishen laughs happily with squinted eyes, lifts the gold ingot slightly forward in a blessing gesture, then smoothly returns to the exact starting pose.`
* **招福大黄 · 待机 (`wangcai_idle`)**：
  `Static camera, solid pure green screen background #00FF00. The fluffy golden Chinese rural dog blinks naturally, pants gently with a happy smile, wags its fluffy tail happily behind it, and the brass bell on its red cord sways slightly. Seamless loop returning to exact starting pose.`
* **锦鲤狸花 · 待机 (`mibao_idle`)**：
  `Static camera, solid pure green screen background #00FF00. The fluffy Chinese Li Hua tabby cat blinks its bright amber-green eyes slowly, twitches one ear gently, its striped tail sways gracefully, and whiskers tremble softly. Seamless loop returning to exact starting pose.`
