# 图标缺失名单

说明：基于 items_full.csv 的 source_file 页面解析 File:XXXX.png，并与 extracted_pck/Items/**/Sprites/*.png.import 的 sprite 名称进行匹配。未匹配项列在下表，并同步生成可手动填写的映射表 docs/icon_manual_map.csv。

| 物品 | 期望 Sprite 名称 | 原因 |
| --- | --- | --- |
| 白眼青龙 | WhiteEyesBlueDragon | sprite not found in extracted_pck |
| 彩虹超级至尊黏黏 | RainbowGoobertOmegaoozePrimeslime | sprite not found in extracted_pck |
| 彩虹魔药 （魔法少女） | RainbowPotion | sprite not found in extracted_pck |
| 彩虹杀戮者黏黏 | RainbowGoobertDeathslushyMansquisher | sprite not found in extracted_pck |
| 彩虹终极圆圆浓稠黏黏 | RainbowGoobertEpicglobUberviscous | sprite not found in extracted_pck |
| 铲铲 | Shovel_item | sprite not found in extracted_pck |
| 大蒜挂壁 | SmellyWall | sprite not found in extracted_pck |
| 大自然编年史：林木 | NatureChronicles | sprite not found in extracted_pck |
| 颠茄剧毒短弓 | BelladonnasShade | sprite not found in extracted_pck |
| 颠茄剧毒弓 | BelladonnasWhisper | sprite not found in extracted_pck |
| 翡翠 | BPB_Emerald_Line | sprite not found in extracted_pck |
| 腐败头盔 | CapofDiscomfort | sprite not found in extracted_pck |
| 哈洛德，仇恨之帽 （战斗法师） | HaroldtheHatefulHat | sprite not found in extracted_pck |
| 号角 | Fanfare | sprite not found in extracted_pck |
| 黑暗百科 | EncyclospediaofDarkness | sprite not found in extracted_pck |
| 黄宝石 | BPB_Topaz_Line | sprite not found in extracted_pck |
| 急速小蜗 | TurboShelly | sprite not found in extracted_pck |
| 尖刺墙 | SpikedWall | sprite not found in extracted_pck |
| 尖牙短弓 | TuskPoker | sprite not found in extracted_pck |
| 坚韧头盔 | CapofResilience | sprite not found in extracted_pck |
| 姜饼杰瑞 | GingerbreadJerry | sprite not found in extracted_pck |
| 骷髅蒂姆 | Tim | sprite not found in extracted_pck |
| 龙鳞靴 | DragonskinBoots_new | sprite not found in extracted_pck |
| 鹿木守护 （酋长） | DeerwoodGuardian | sprite not found in extracted_pck |
| 魔法魔药 | ManaPotion | sprite not found in extracted_pck |
| 魔法视觉 | ArcaneVision | sprite not found in extracted_pck |
| 黏黏派对 | ItsSlimeTime | sprite not found in extracted_pck |
| 强力恶魔烧瓶 | StrongDemonicFlask | sprite not found in extracted_pck |
| 强力吸血魔药 | StrongVampiricPotion | sprite not found in extracted_pck |
| 强力英勇魔药 | StrongHeroicPotion | sprite not found in extracted_pck |
| 神圣魔药 | DivinePotion | sprite not found in extracted_pck |
| 生命魔药 | HealthPotion | sprite not found in extracted_pck |
| 锁链鞭 | ChainWhip | sprite not found in extracted_pck |
| 天命弓 | FortunasGrace | sprite not found in extracted_pck |
| 吸血鬼梳子 （吸血鬼夫人） | NocturnalLockLifter | sprite not found in extracted_pck |
| 小丑牌 | Jimbo | sprite not found in extracted_pck |
| 幸运招财猫 | Manekineko | sprite not found in extracted_pck |
| 血腥镰刀 | BloodHarvester | sprite not found in extracted_pck |
| 摇晃雪人 | WonkySnowman | sprite not found in extracted_pck |
| 一碗零食 （兽王） | BigBowlofTreats | sprite not found in extracted_pck |
| 英勇魔药 | HeroicPotion | sprite not found in extracted_pck |
| 硬化魔药 | StoneSkinPotion | sprite not found in extracted_pck |
| 幽灵獾 | BadgerSpiritCompanion | sprite not found in extracted_pck |
| 幽灵猫头鹰 | OwlSpiritCompanion | sprite not found in extracted_pck |

手动映射表路径：`docs/icon_manual_map.csv`（填写 manual_sprite_name 后将优先生效）。
填写说明：
- manual_sprite_name 使用 extracted_pck/Items/**/Sprites/*.png.import 的文件名（去掉 .png）。
- 例：`WhiteEyesBlueDragon` 可尝试手动填为 `WhiteEyedBlueDragon`（若该 sprite 存在）。
