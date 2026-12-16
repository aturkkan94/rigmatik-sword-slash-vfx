# Rigmatik Sword Slash VFX (Godot 4)

7 free stylized sword effects for Godot 4.5+: a sword slash, four sword trails (fire, frost, neon, arcane), a blood
slash and an impact spark burst. Made with [Rigmatik](https://rigmatik.com/?utm_source=godot&utm_medium=assetlib),
a free browser editor for game characters, animation and effects.

![Demo](screenshots/demo.png)

## What's inside

| Effect | Scene |
| --- | --- |
| Sword Slash | `addons/rigmatik_sword_slash_vfx/sword_slash/sword_slash.tscn` |
| Fire Sword Trail | `addons/rigmatik_sword_slash_vfx/fire_trail/fire_trail.tscn` |
| Frost Sword Trail | `addons/rigmatik_sword_slash_vfx/ice_trail/ice_trail.tscn` |
| Neon Sword Trail | `addons/rigmatik_sword_slash_vfx/neon_trail/neon_trail.tscn` |
| Arcane Sword Trail | `addons/rigmatik_sword_slash_vfx/arcane_trail/arcane_trail.tscn` |
| Blood Slash | `addons/rigmatik_sword_slash_vfx/blood_slash/blood_slash.tscn` |
| Impact Sparks | `addons/rigmatik_sword_slash_vfx/spark/spark.tscn` |

`demo/demo.tscn` swings a stand-in blade with each effect (open this repository as a project and press Play).

## Using a sword trail

The trail is drawn live: it follows your weapon as your game swings it.

1. Instance the effect scene under your weapon.
2. Put its `Obje` node at the grip, with +Y along the blade, and move `Obje/Uc` to the blade's tip.
3. Turn off `autoplay` and call `play()` when the swing starts. The trail draws while the effect plays and breaks
   up after it. `finished` is emitted at the end.

Impact Sparks is a one-shot burst: place it where the hit lands and call `play()`.

`set_look(tint, gain, speed)` changes colour, brightness and speed for one use without touching the others.

## Change it

Want another colour, size or timing? Every effect has a page on [rigmatik.com/explore](https://rigmatik.com/explore?utm_source=godot&utm_medium=assetlib):
press **Open in Rigmatik**, change it in the browser and export it again for Godot, Unity or Unreal. Free, no install.

## Support

These effects are free. If they help your game, you can [sponsor Rigmatik on GitHub](https://github.com/sponsors/aturkkan94): it keeps the free packs coming.

## Licence

[CC BY 4.0](LICENSE). Use them in any project, commercial ones included; credit "VFX by Rigmatik, rigmatik.com".
