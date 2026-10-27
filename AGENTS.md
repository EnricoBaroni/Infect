# Agent guidance

Use the source code as the runtime source of truth. Read `docs/implementation/AGENT_CONTEXT.md` and only the current implementation documents and scripts needed for the task. Preserve user changes, audits, backlogs, and historical documents; make focused edits.

## Current demo combat foundation

- Player base resource: `player/player_base_stats.tres`; starting/current health and maximum health are 3.
- Run starts with 8 DNA (`Global.drops`); run reset restores 8.
- Base tear volley: 4 projectiles per firing action (one main direction plus three spread directions).
- Every projectile independently has a 5% base chance to infect (luck-adjusted). A proc is green, deals its normal projectile damage, and also applies infection.
- A normal enemy creates one drop worth 1; an infected enemy creates one worth 2. On pickup, if the player is missing health, one value heals one health point and any remaining value becomes DNA.
- Active shop stocks are explicit demo pools defined by the shop stand scripts; legacy gachapon resources remain for reference. The categories are Adaptations (Blood Clot, Roid Rage, Screw, Cat-O-Nine-Tails, Growth Hormones), Economy/Infection (Green Bounty, Patient Zero, Contagious Shot, Steam Sale, Lab Coupon), and Attack Mutations (Cricket's Body, Spoon Bender, Rubber Cement, 20/20, Soy Milk, Proptosis, Lord of the Pit).
- The three stands start at 3/5/8 DNA. A purchase restocks and raises only that stand's base price by 1. Floor reset rerolls offers and resets these prices while preserving DNA. Steam Sale applies before one Lab Coupon use is deducted.
- Soy Milk modifiers apply after additive stat effects; Proptosis scales bullets by traveled distance; Lord of the Pit ignores Bush/Grass layer 7 while preserving walls and enemy collision. 20/20 duplicates each of the four base trajectories into a nearby pair while preserving its 20% damage reduction.
- Projectile fragments inherit the parent projectile's infection result; they never roll infection again. Cricket's Body remains limited to one fragment generation.
- Active floor configurations explicitly assign four floor slots. Floors 1–2 use the existing family-one content. Floors 3–4 are empty family-two placeholders; a transition into a missing configuration is blocked without changing floor, shop prices, or DNA.
- Normal generated combat rooms use the explicit seven-enemy allowlist in `world/world_dungeon_random.gd`: Bat, Bully, Globin, Host, Nerd, Pooter, and Rapper. Charger is excluded because its attack handler is empty; Hopper has no movement/attack behavior; Mulligan has no attack behavior. Their scenes and resources remain preserved.
- Infection applies its speed multiplier once and preserves the enemy's other effective speed modifiers. Enemy feedback is composed with its existing state tint (including Host open/closed state).
- Projectiles are room-owned, expire by range or lifetime, and are cleared on room deactivation. Damage and homing are constrained to the projectile's owner room. Fragments inherit the resolved infection state and retain their existing generation limits. Drops and hit/death effects are room-owned.
- Enemy spawn candidates come only from `Marker2D` spawn points; obstacle nodes under the spawn-point container are not treated as markers. Active enemy masks include wall, enemy, and Bush/Grass layers; Lord of the Pit continues to remove only the configured obstacle layer and restores the original mask.

Do not infer visual/gameplay validation from static inspection. Report implemented, statically validated, and gameplay validated separately.
