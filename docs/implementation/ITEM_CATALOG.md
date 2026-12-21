# Infect item catalog

Source: unique `ItemData` resources under `items/data/`. Current shop allowlists determine current obtainability. Each item has a dedicated cropped HUD icon sourced from the supplied Isaac misc sheet.

| ID | Name | Description | Category | Current availability | Status | Resource | Icon |
|---|---|---|---|---|---|---|
| blood_clot | Blood Clot | Damage up. | Adaptations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/blood_clot.tres` | `res://assets/items/icons/blood_clot.png` |
| cat_o_nine_tails | Cat-O-Nine-Tails | Damage and shot speed up. | Adaptations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/cat_o_nine_tails.tres` | `res://assets/items/icons/cat_o_nine_tails.png` |
| contagious_shot | Contagious Shot | Infection procs let a projectile continue through one additional enemy. | Economy / Infection | Shop pool | Implemented; runtime effect resource connected | `res://items/data/contagious_shot.tres` | `res://assets/items/icons/contagious_shot.png` |
| crickets_body | Cricket's Body | Tears burst into extra shards. | Attack Mutations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/crickets_body.tres` | `res://assets/items/icons/crickets_body.png` |
| green_bounty | Green Bounty | Infected kills increase their physical pickup's value. | Economy / Infection | Shop pool | Implemented; runtime effect resource connected | `res://items/data/green_bounty.tres` | `res://assets/items/icons/green_bounty.png` |
| growth_hormones | Growth Hormones | Speed and damage up. | Adaptations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/growth_hormones.tres` | `res://assets/items/icons/growth_hormones.png` |
| lab_coupon | Lab Coupon | Discounts one shop offer by 1 DNA on each plant. | Economy / Infection | Shop pool | Implemented; runtime effect resource connected | `res://items/data/lab_coupon.tres` | `res://assets/items/icons/lab_coupon.png` |
| lord_of_the_pit | Lord of the Pit | Pass through bushes and grass. | Attack Mutations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/lord_of_the_pit.tres` | `res://assets/items/icons/lord_of_the_pit.png` |
| patient_zero | Patient Zero | An infected enemy has a chance to infect the nearest nearby enemy when it dies. Luck improves the chance. | Economy / Infection | Shop pool | Implemented; runtime effect resource connected | `res://items/data/patient_zero.tres` | `res://assets/items/icons/patient_zero.png` |
| proptosis | Proptosis | Tears start large and powerful, then shrink and lose damage with distance. | Attack Mutations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/proptosis.tres` | `res://assets/items/icons/proptosis.png` |
| roid_rage | Roid Rage | Speed up. | Adaptations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/roid_rage.tres` | `res://assets/items/icons/roid_rage.png` |
| rubber_cement | Rubber Cement | Tears bounce off walls. | Attack Mutations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/rubber_cement.tres` | `res://assets/items/icons/rubber_cement.png` |
| screw | Screw | Tears and shot speed up. | Adaptations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/screw.tres` | `res://assets/items/icons/screw.png` |
| soy_milk | Soy Milk | Fires about five times faster for 20% damage per tear. | Attack Mutations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/soy_milk.tres` | `res://assets/items/icons/soy_milk.png` |
| spoon_bender | Spoon Bender | Homing tears. | Attack Mutations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/spoon_bender.tres` | `res://assets/items/icons/spoon_bender.png` |
| steam_sale | Steam Sale | Shop prices are halved. | Economy / Infection | Shop pool | Implemented; runtime effect resource connected | `res://items/data/steam_sale.tres` | `res://assets/items/icons/steam_sale.png` |
| twenty_twenty | 20/20 | Adds a nearby partner tear to each of your four firing paths at reduced damage. | Attack Mutations | Shop pool | Implemented; runtime effect resource connected | `res://items/data/twenty_twenty.tres` | `res://assets/items/icons/twenty_twenty.png` |

Total distinct ItemData resources: 17. Active obtainable in current shop: 17.

### Counts

- Adaptations: 5
- Economy / Infection: 5
- Attack Mutations: 7
- Implemented and obtainable in active shop pools: 17
- Defined but disabled, prototype-only or incomplete: 0
