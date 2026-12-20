# Abyss Ring · v0.3

## iPhone / Xogot

در Xogot سازگار با Godot 4.7 شاخهٔ `main` را کلون کنید یا تغییرات همین شاخه را Pull کنید. `project.godot` در ریشهٔ مخزن است. پس از پایان Import، گوشی را افقی بگیرید و Play و سپس BEGIN را بزنید. شاخهٔ gh-pages برای مرورگر است.

جهت‌ها پایین سمت چپ و JUMP پایین سمت راست هستند. برای پرش بلند، در حال حرکت دکمهٔ پرش را نگه دارید. از تیغه‌های قرمز بپرید. شعلهٔ آبی محل بازگشت موقت است. رسیدن به حلقه فصل بعد را باز می‌کند. پیشرفت فصل‌ها و بهترین تعداد خاطره روی دستگاه ذخیره می‌شوند. پیش از حذف پروژه از تغییرات و ذخیره‌های محلی نسخهٔ پشتیبان بگیرید.

## Changes from 0.2
- Cell Thirteen: a 16-frame awakening, motion-driven recovery and a new light knight. To replay the intro with an existing save select CHAPTERS > 01.
- 400 px/s run, new jump tuning, 5 new backdrops, swinging chains, torch shimmer, rippling water and seven moving lifts.
- From chapter 2: hold HIT (J or X) for a gauntlet strike or jump over wardens.
- [Level design and testing notes (FA)](DESIGN.md)

- Foot anchors and solid platform edge aligned with collision surface.
- Five chapters, 41 optional shards, crystal hazards, checkpoints, timed runs and story fragments.
- Simultaneous directional and jump touch input. Pause, chapter select, local progression and sound toggle.
- Desktop: A/D or arrows, Space to jump, Esc to pause, R to respawn.
- Art: GPT-Image-2.6 Flare. This is a development build, not an App Store release.

## Regression test (Godot 4.7)

```sh
godot --headless --import
godot --headless --fixed-fps 60 -s tests/crossing.gd
```
