# Peaceful Days Mod Kit

Everything needed to make mods for Peaceful Days. A mod can change the game's data (items, shops, recipes, texts,
languages), its images, sounds and fonts, and, with C#, how the game works. The first two need no code.

Mods work on Windows, Linux and macOS, not on phones and not in the demo.

## Before you start

- `libs/` has the game's assemblies, for mods with code: what mods can use, without the code behind it. `reference/` has
  the game's JSON files, to look things up in. Both are replaced when the game is updated, so get the kit again then (`git
  pull`, or a new download). Don't put any of them in a mod.
- Mods with code need the [.NET 10 SDK](https://dotnet.microsoft.com/download).
- The `.bat` files are for Windows. Elsewhere, run the scripts in `tools/` with PowerShell 7, or `dotnet build` a mod
  and copy its `bin/Debug/net10.0` folder.

## Make a mod

1. Run `create_mod.bat`. It asks for a name and whether the mod has code, and creates `Mods/<Name>/`.
2. Put in what the mod changes (see below).
3. Run `build_mods.bat`. Each finished mod is a folder in `dist/`.
4. Run `install_mods.bat`. It copies them to the game's mods folder, `%APPDATA%\Peaceful Days Game\mods`.
5. Start the game. **Mods** on the title screen lists them, turns them on and off, and sets the order they load in.
   Later mods win where two change the same thing.

To share a mod, zip its folder from `dist/`. Players put the `.zip` into their mods folder as it is, or unzip it there
(**Mods** has a key that opens the folder). To update a mod, replace the old one: an unzipped mod is used before a zipped
one with the same `Id`.

## What is in a mod

```
SakuraMochi/
  manifest.json      required
  preview.png        the picture on the Steam Workshop (or .jpg, .gif), smaller than 1 MB
  data/              changes to the game's JSON files
  pack/              images, sounds and fonts
  SakuraMochi.dll    code
  *.zip, *.pck       Godot resource packs
```

`manifest.json`:

| Field | |
|---|---|
| `Id` | Required, and different from every other mod's: `yourname.modname`. |
| `Name`, `Version`, `Author`, `Description` | Shown in the game. |
| `DllName` | The mod's assembly. Leave it out for a mod without code. |
| `RequiredGameVersion` | The oldest game version the mod works with, such as `1.0.40`. Empty for any. |

## Changing the game's data

Find the file in `reference/`, and make one at the same path in the mod's `data/` folder with **only what changes**:

`reference/Game/Managers/DataManager/Databases/Items.json` → `data/Game/Managers/DataManager/Databases/Items.json`

```json
[
  { "itemId": "Mochi", "shipPrice": 500 },
  { "itemId": "SakuraMochi", "textKey": "SakuraMochi", "tags": "cookedFood", "shipPrice": 240 }
]
```

- A row with the id of one of the game's rows changes only the fields it has. Any other row is new.
- The id is the first field of the file's rows (`itemId`, `ItemId`, `key`, ...). In `Shop.json` it is `ItemId` and
  `ShopId` together. `MapConnections.json` and `MinimapAreaConfig.json` have no ids, so mods can only add to them.
- A list inside a row replaces the game's whole list. Rows can't be removed.

Texts are in `Game/Assets/Localization`. The languages the game doesn't have a text for show it in English.

A new language is a row in `Game/Assets/SupportedLanguages.json`, with its texts in the localization files under the
same key. See the `Japanese` example.

## Changing images, sounds and fonts

Put a file in `pack/` at the path the game has it at, without `res://`: `pack/Game/Assets/Image/Items/Textures/Mochi.png`
replaces the mochi's icon. A path the game doesn't have adds a file: a new item's icon goes to
`pack/Game/Assets/Image/Items/Textures/<itemId>.png`.

These work: `.png` `.jpg` `.webp` `.svg`, `.ogg` `.mp3` `.wav`, `.ttf` `.otf`. Keep the size of the image you replace,
and the file type of the sound.

For Godot scenes and resources (`.tscn`, `.tres`), set `<ResourcePack>zip</ResourcePack>` in the mod's project file, or
put a `.zip` or `.pck` exported from Godot next to `manifest.json`.

## Code

A mod's assembly has one class that extends `Mod`. The game creates it while it starts, before it loads its data.

- `[Inject]` on a field gets one of the game's services: `IGameLogger<T>`, `IEventBus`, and the other interfaces in
  `Game.Contracts`.
- [Harmony](https://harmony.pardeike.net/articles/patching.html) patches change the game's methods. Every class with
  `[HarmonyPatch]` is applied by itself.
- Your own Godot nodes work, if their classes are `partial`. Create them in code: scenes can't have a mod's scripts.
- `Manifest.ModPath` is the mod's folder, to read files of its own from. Save files in `user://` instead: the folder of a
  zipped mod is replaced when the `.zip` changes.

Useful places to start from:

| To do something | Use |
|---|---|
| once all the game's data is loaded | a postfix on `DataManager.OnDataLoaded` |
| when a save is loaded or a new game starts | `IEventBus.Subscribe<GameSessionStartedEvent>` |

Players can only be sure of what a mod's code does if they trust who made it: it can do anything the game can.

## On the Steam Workshop

1. In Steam, open the game's **Properties** and put `--workshop-upload` in the **Launch Options**. Start the game from
   Steam: started from its folder, it doesn't get the option.
2. In **Mods**, select your mod and press the key for **Upload to Workshop**. The mod has to be in your mods
   folder. Everything in the mod's own folder is uploaded.
3. The first time, this makes a new item with the name and description from `manifest.json`. Only you can see it. Its page
   opens in Steam: accept the Workshop's terms if it asks, change the page as you like, and make the item public there.

After that, uploading the mod again updates the same item: the files, the picture, and a change note with the `Version`. It
leaves the title, the description and who can see it alone.

Which item belongs to a mod is in `%APPDATA%\Peaceful Days Game\workshop_items.json`, by the mod's `Id`. To update a mod
from another computer, copy that file, or write it: `{ "yourname.modname": 1234567890 }`, with the number from the address
of the item's page. Without it, the game makes a second item.

Only upload what you made or may share.

## Mods and saves

Items of a mod stay in a save when the mod is turned off. They show as a **?** until it is back on. That is only so for
items the player holds or stores. A save may not load when something else of a missing mod is in it, so before removing
a mod that adds crops, machines, furniture or recipes, take up what is placed and let machines finish.

## Examples

| Mod | Shows |
|---|---|
| `SakuraMochi` | A new dish without code: item, recipe, shop entry, texts, icon |
| `Japanese` | A new language without code |
| `HelloWorld` | Code: a service, an event and a Harmony patch |

## When something doesn't work

The log is `%APPDATA%\Peaceful Days Game\logs\godot.log`. It says which mods loaded, which files they replaced, and what
was left out and why.

| | |
|---|---|
| The mod isn't in the list | `manifest.json` has to be directly in the mod's own folder in `mods/`, or in a `.zip` there, at its root or in one folder. It needs an `Id`. |
| The game says it turned mods off | A mod failed to load, or the game couldn't read its data with them. Fix what the log says, and turn it on again in **Mods**. |
| A data change does nothing | The path or the id doesn't match the game's. The log names files the game doesn't have. |
| The game doesn't start with a mod | Start it with `--disable-mods`. |

## License

The mods you make are yours. The kit's scripts and examples are under the MIT License. The game's own files, in `libs/`
and `reference/`, are only for making mods for Peaceful Days. See [LICENSE](LICENSE).
