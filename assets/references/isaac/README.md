# Isaac reference assets supplied for Infect

These are user-supplied reference/source images. Preserve the originals.
Inspect frame layouts and existing Infect scene/import conventions before integration.
Do not assume every sheet uses a uniform grid or that every frame is used.
Use these as development assets only; verify licensing/permissions before public distribution.

## Suggested mapping from the user

| Infect target | Candidate reference | Notes |
|---|---|---|
| ReturningBlade | `tears/scythe_tears.png` | Scythe-like projectile; inspect animation and orientation. |
| RemoteOrb | `tears/dark_matter_tears.png` | Dark Matter tear candidate; inspect frames/scale. |
| OrbitShot | `tears/tears_pop.png` | Candidate visual for orbiting shots, not a mechanical dependency. |
| ExpandingRing | `tears/pupula_tears.png` or custom ring derived from existing effects | Inspect before selecting; avoid arbitrary stretch. |
| LobBurstProjectile | `tears/tears_hugry.png` | Hungry Tears candidate for growth/burst effect. |
| Infection tear | `tears/mysterious_liquid_tears.png` | Candidate visual. |
| Piercing tear | `tears/cupids_arrow_tears.png` | Candidate visual. |
| Charger boss | `bosses/delirium_forms_spritesheet.png` | Extract only the required form/frames; sheet contains multiple forms. |
| Floor 4 boss | `bosses/baby_plum_spritesheet.png` | Extract animation frames, excluding title/portrait unless needed. |
| Boss/floor exit | `doors/trapdoor_corpse_big.png`, `doors/door_11_wombhole_blue.png`, `doors/door_11_trapdoor.png` | Choose based on current transition scene and animation needs. |
| Additional room/door visuals | `doors/` | 81 door/portal images. Inspect relevant variants. |
| Poop-related visuals | `misc/poop_spritesheet.webp` | Inspect only if a current Infect feature needs these sprites. |

## Image inventory

### tears/
- `8inchnails_tears.png` — 256×128, RGBA
- `booger_tears.png` — 256×48, RGBA
- `bullet_tears.png` — 256×128, RGBA
- `bulletatlas.png` — 1024×512, RGBA
- `chaos_card_tear.png` — 64×64, RGBA
- `coin_tears.png` — 256×128, RGBA
- `coin_tears_player.png` — 192×192, RGBA
- `cupids_arrow_tears.png` — 256×128, RGBA
- `dark_matter_tears.png` — 256×128, RGBA
- `dark_matter_tears_effect.png` — 256×64, RGBA
- `deadeye_tears_effect.png` — 64×64, RGBA
- `diamond_tears.png` — 256×128, RGBA
- `effect_015_tearpoofnotear.png` — 256×256, RGBA
- `eraser_tears.png` — 128×32, RGBA
- `fetus_tears.png` — 160×224, RGBA
- `fetus_tears_black.png` — 160×224, RGBA
- `fetus_tears_blue.png` — 160×224, RGBA
- `fetus_tears_green.png` — 160×224, RGBA
- `fetus_tears_grey.png` — 160×224, RGBA
- `fetus_tears_red.png` — 160×224, RGBA
- `fetus_tears_white.png` — 160×224, RGBA
- `fire_mind_tears.png` — 256×128, RGBA
- `fire_mind_tears_effect.png` — 256×64, RGBA
- `fist_tears.png` — 256×64, RGBA
- `glaucoma_tears.png` — 256×128, RGBA
- `godsflesh_tears.png` — 256×128, RGBA
- `holylight_tears_effect.png` — 256×256, RGBA
- `ice_tears.png` — 256×64, RGBA
- `key_tears.png` — 128×128, RGBA
- `key_tears_blood.png` — 128×128, RGBA
- `littlehorn_tears_effect.png` — 256×256, RGBA
- `lost_contact_tears.png` — 256×128, RGBA
- `metallic_tears.png` — 256×64, RGBA
- `mysterious_liquid_tears.png` — 256×128, RGBA
- `mysterious_tears_effect.png` — 256×128, RGBA
- `needle_tears.png` — 256×128, RGBA
- `puke_bullets.png` — 256×64, RGBA
- `pupula_tears.png` — 256×128, RGBA
- `rock_tears.png` — 256×64, RGBA
- `sad_tears.png` — 256×256, RGBA
- `sad_tears_blood.png` — 256×256, RGBA
- `scythe_tears.png` — 640×768, RGBA
- `spore_tears.png` — 256×48, RGBA
- `steven_tears.png` — 128×64, RGBA
- `tear_bloodytrail.png` — 256×32, RGBA
- `tearhalo.png` — 32×32, RGBA
- `tears_balloon.png` — 256×64, RGBA
- `tears_balloon_bomb.png` — 256×64, RGBA
- `tears_balloon_brimstone.png` — 256×64, RGBA
- `tears_belial.png` — 256×128, RGBA
- `tears_bone.png` — 256×48, RGBA
- `tears_brokenbone.png` — 256×48, RGBA
- `tears_cross.png` — 64×32, RGBA
- `tears_egg.png` — 256×48, RGBA
- `tears_explosivo.png` — 256×128, RGBA
- `tears_hugry.png` — 256×128, RGBA
- `tears_multidimensional.png` — 256×128, RGBA
- `tears_pop.png` — 256×128, RGBA

### doors/
- `door_00_diceroomdoor.png` — 192×240, RGBA
- `door_00_reddoor.png` — 192×240, RGBA
- `door_00_sacrificeroomdoor.png` — 192×240, RGBA
- `door_00_shopdoor.png` — 192×240, RGBA
- `door_00x_planetariumdoor.png` — 192×240, RGBA
- `door_01_bluewombdoor.png` — 192×240, RGBA
- `door_01_burningbasement.png` — 192×240, RGBA
- `door_01_corpse2door.png` — 192×240, RGBA
- `door_01_corpsedoor.png` — 192×240, RGBA
- `door_01_gehennadoor.png` — 192×240, RGBA
- `door_01_mausoleumdoor.png` — 192×240, RGBA
- `door_01_minesdoor.png` — 192×240, RGBA
- `door_01_normaldoor.png` — 192×240, RGBA
- `door_01x_ghostexit.png` — 128×256, RGBA
- `door_02_treasureroomdoor.png` — 192×240, RGBA
- `door_02_treasureroomdoor_devil.png` — 192×240, RGBA
- `door_02b_chestroomdoor.png` — 192×240, RGBA
- `door_03_ambushroomdoor.png` — 128×192, RGBA
- `door_04_selfsacrificeroomdoor.png` — 192×240, RGBA
- `door_04_selfsacrificeroomdoor_nospikes.png` — 192×240, RGBA
- `door_05_arcaderoomdoor.png` — 128×240, RGBA
- `door_07_devilroomdoor.png` — 192×240, RGBA
- `door_07_holyroomdoor.png` — 192×240, RGBA
- `door_08_holeinwall.png` — 256×256, RGBA
- `door_08_holeinwall_cathedral.png` — 256×256, RGBA
- `door_08_holeinwall_caves.png` — 256×256, RGBA
- `door_08_holeinwall_corpse.png` — 256×256, RGBA
- `door_08_holeinwall_darkroom.png` — 64×64, RGBA
- `door_08_holeinwall_depths.png` — 256×256, RGBA
- `door_08_holeinwall_utero.png` — 256×256, RGBA
- `door_08_holeinwall_womb.png` — 256×256, RGBA
- `door_09_bossambushroomdoor.png` — 128×192, RGBA
- `door_10_bossroomdoor.png` — 256×240, RGBA
- `door_10_bossroomdoor_rails.png` — 128×192, RGBA
- `door_11_corpsehole.png` — 128×128, RGBA
- `door_11_trapdoor.png` — 256×256, RGBA
- `door_11_wombhole.png` — 128×128, RGBA
- `door_11_wombhole_blue.png` — 128×128, RGBA
- `door_12_cellardoor.png` — 192×240, RGBA
- `door_13_librarydoor.png` — 192×240, RGBA
- `door_13_librarydoor_0.png` — 192×240, RGBA
- `door_14_depthsdoor.png` — 192×240, RGBA
- `door_15_bossrushdoor.png` — 192×192, RGBA
- `door_16_doublelock.png` — 128×240, RGBA
- `door_17_bardoor.png` — 128×48, RGBA
- `door_18_crackeddoor.png` — 128×48, RGBA
- `door_19_sheoldoor.png` — 192×240, RGBA
- `door_20_secrettrapdoor.png` — 256×256, RGBA
- `door_21_darkroomdoor.png` — 192×240, RGBA
- `door_22_cathedraldoor.png` — 192×240, RGBA
- `door_23_chestdoor.png` — 192×240, RGBA
- `door_24_megasatandoor.png` — 256×256, RGBA
- `door_25_wombdoor.png` — 192×240, RGBA
- `door_26_paytoplaydoor.png` — 128×240, RGBA
- `door_27_drownedcaves.png` — 192×240, RGBA
- `door_28_scarredroomdoor.png` — 192×240, RGBA
- `door_29_doortobluewomb.png` — 192×192, RGBA
- `door_29_doortobluewomb_blue.png` — 192×192, RGBA
- `door_30_hushdoor.png` — 256×256, RGBA
- `door_31_treasureroomdoorgreed.png` — 192×240, RGBA
- `door_32_exitdoor.png` — 128×240, RGBA
- `door_chain_downpour.png` — 128×240, RGBA
- `door_closet_red.png` — 256×96, RGBA
- `door_downpour.png` — 192×240, RGBA
- `door_downpour_mirror.png` — 128×100, RGBA
- `door_downpour_mirror_mask.png` — 64×64, RGBA
- `door_house.png` — 256×96, RGBA
- `door_house_cracked.png` — 256×96, RGBA
- `door_mausoleum.png` — 128×192, RGBA
- `door_mausoleum_alt.png` — 128×192, RGBA
- `door_mines.png` — 128×240, RGBA
- `door_mines_mineshaft_dark.png` — 512×96, RGBA
- `door_mines_mineshaft_light.png` — 128×240, RGBA
- `door_mines_planks.png` — 128×48, RGBA
- `door_momsheart.png` — 128×240, RGBA
- `secretshop_trapdoor.png` — 256×256, RGBA
- `trapdoor_corpse_big.png` — 128×128, RGBA
- `trapdoor_downpour.png` — 216×72, RGBA
- `trapdoor_mausoleum.png` — 216×216, RGBA
- `trapdoor_mines.png` — 144×144, RGBA
- `voidtrapdoor.png` — 128×128, RGBA

### bosses/
- `baby_plum_spritesheet.png` — 522×734, RGBA
- `delirium_forms_spritesheet.png` — 512×448, RGBA

### misc/
- `poop_spritesheet.webp` — 236×293, RGBA
