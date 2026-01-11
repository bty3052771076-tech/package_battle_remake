# Enemy/Level/Economy/Battle Config Tables (PCK + Wiki)

## Sources
- Extracted PCK: `D:\AI\codex\remake_backpack_battles\extracted_pck`
- Offline wiki mirror: `D:\AI\codex\review_package_battle_wiki\content\pages`
- Only directly readable `.tres` resources were parsed. Compiled `.gde` and GDEC CSVs are not decoded.

## Output tables
### PCK-derived (readable)
- Class base stats (battle/economy): `docs/class_base_stats.csv`
- Class starting items layout (battle/economy): `docs/class_starting_items.csv`
- Round duration curve (level/round): `docs/round_duration_curve.csv`
- Block/shield scale curve (battle): `docs/block_shield_scale_curve.csv`

### Wiki-derived (rules/data)
- Round gold/health by round (level/economy): `docs/round_gold_health.csv`
- Shop rarity chances by round (economy): `docs/shop_rarity_chance_by_round.csv`
- Shop rules (economy): `docs/shop_rules.csv`
- Trade bonus items (economy): `docs/trade_bonus_items.csv`
- Battle effects (battle): `docs/battle_effects.csv`
- Home/away resolution rules (battle): `docs/home_away_rules.csv`
- Battle log stats list (battle): `docs/battle_log_stats.csv`
- Win/round rules (level): `docs/round_win_rules.csv`
- Matchmaking/opponent rules (enemy): `docs/opponent_matchmaking_rules.csv`

## Data availability
See: `docs/enemy_level_economy_battle_data_availability.csv`

## Notes
- Enemy pools, round generation, economy settlement, and full combat rules appear to be stored in compiled scripts or encrypted tables.
- Wiki-derived rules are used where PCK data is not readable.
- If you want deeper extraction, we need decrypted `.gde` and GDEC resources or source scripts.
