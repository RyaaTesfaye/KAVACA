Free Dungeon Tileset 16x16 (made with pixemith.com)
===================================================

Top-down (3/4 view) dungeon tiles, props and 500 animated items. CC0: use it for anything.

Tiles (tileset/dungeon_tileset.png, 8 columns x 10 rows, ids and names in tileset/tile_index.txt)
  floors: 3 stone floors, cracked x2, mossy x2, rubble, bones, drain grate,
          floor shadow (goes under a wall face), red carpet (3x3), pressure plate (up / down)
  walls:  wall tops with every edge and inner corner, 1-tile-thick wall pieces,
          wall faces (plain x2, left / right ends, cracked, mossy, barred window,
          red and blue banner, door closed / open)
  hazards: animated water and lava (+ edge rows), animated spikes, pit with edge,
          stairs up / down

Props (props/, transparent PNG, outlined)
  barrel, crate, pot, broken pot, skull, bones, skull pile, cobweb, chains,
  key, coins, potions (red / blue / green), lever (off / on), chest (closed / open),
  table 32x16, bookshelf 16x32, pillar 16x32

Animated (sprites-animated/: GIF, sheet and frame 0; Godot SpriteFrames; Aseprite JSON)
  torch_wall 16x16 (4 frames), brazier 16x32 (4), candles 16x16 (4), chest_opening 16x16 (4, play once)

Animated items (500, items/): every item is 16x16, 4 frames, and never touches the cell border
  potions 50, gems 50, crystals 24, weapons 72, staffs 36, shields 36, armor 43, valuables 68, books 30, food 16, fire 30, magic 38, chests 7
  potions with rising bubbles, gems / weapons / armour / keys with a shine and sparkle,
  spinning coins, glowing crystals, staffs, orbs and mushrooms, coloured fire (torch, candle,
  lantern, campfire, fire bowl in 6 flame colours), waving banners, swirling portals,
  rune circles, chests that open (6 materials) and a mimic.
  items/<category>_sheet.png   one item per row, 4 frames (+ Aseprite / Phaser .json with a tag per item)
  items/<category>/            one *_strip4.png per item (GameMaker, Construct, GDevelop)
  godot/items/                 SpriteFrames per category, animation name = item name
  items/preview/               animated GIF of every category
  items/items_index.txt        every item name and its row

Ready-made map
  tiled/sample_dungeon.tmx    open in Tiled (layers: ground, walls, objects; water, lava and spikes animate)
  preview/                    the map as PNG, 2x PNG and animated GIF with torch light

How the walls work
  Draw the wall mass with wall_top tiles. On the row where the wall faces the player,
  use a wall_face tile instead, then floor_shadow under it. Hang torch_wall, chains
  or banners on the face row.

Engines
  Tiled:   tiled/*.tsx and the sample map.
  Godot 4: godot/dungeon_tileset.tres (TileSet, 16x16) and *_frames.tres (AnimatedSprite2D).
           Animated tiles: in the TileSet editor select water_0 / lava_0 / spikes_0,
           set Animation > Columns to 4 and give each frame a duration.
  Unity:   import the PNG, Sprite Mode Multiple, Filter Point, Compression None,
           Pixels Per Unit 16, Sprite Editor > Slice > Grid By Cell Size 16x16.
  GameMaker / Construct / GDevelop: use the *_sheet.png strips (frames left to right).
  Phaser / PixiJS / Defold: aseprite-phaser/*.json atlases.
  Pixemith: pixemith-projects/*.pixemith, open free at https://app.pixemith.com

Matches the other free Pixemith packs (Nature Tileset, Village Map Pack, top-down RPG characters).

Made with Pixemith (pixemith.com), a free pixel art & sprite animation editor in your browser.
