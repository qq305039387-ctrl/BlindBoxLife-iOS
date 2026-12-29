# 盲盒契约 v13.0 · 声色同频配音扩展指南

App 已内置 `VoiceCompanionEngine`（基于 iOS 原生高拟真中文语音合成 + 3 种人设声线调校）以及全套解压 Sound UX 音效和国风 Lo-Fi 氛围音。

如果你后续想替换为自己录制或 AI 生成的真人/声优精配音频（`.m4a` / `.mp3` / `.wav`），只需按以下命名放入 `Sources/Resources/Voices/` 目录并重新编译，引擎会自动优先播放真实音频：

- `mibao_line.m4a`（锦鲤狸花 · 元气傲娇少女音）
- `caishen_line.m4a`（财神爷 · 奶气喜庆小童音）
- `wangcai_line.m4a`（招福大黄 · 慵懒温和青年音）
- `fortuna_line.m4a` / `xiaoju_line.m4a` / `axing_line.m4a` / `yuelao_line.m4a` / `tianguan_line.m4a`
