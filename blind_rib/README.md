# Modular roman blind rib with press-in magnets

A printable replacement for the plastic ribs in IKEA RINGBLOMMA roman blinds (630, 832 and 1190 mm ribs). The originals break at the clip openings, and then the magnets fall out. This version has **no clip and no slot**. Each 10 x 3 mm round magnet presses into an open round pocket in a solid section of the rib, with a drop of glue. No print pause needed.

## How it goes together

Each rib is printed in segments that fit a 220 mm bed, joined with 30 mm couplers that slide inside the hollow bar. Push-fit; add a drop of CA glue if loose. There are two end parts, `end_a` and `end_b`, which are mirror images. The rib section isn't symmetric, so one end flipped around wouldn't line up with the rest. Each end has its magnet centred 149.25 mm from the rib end, the same spot as the original (the original opening starts 142 mm from the end and is 14.5 mm long).

| Rib | Print per rib | Files |
|---|---|---|
| 630 mm | end_a + end_b (210) + 1 middle (210) + 2 couplers | `rib_630/` |
| 832 mm | end_a + end_b (208) + 2 middles (208) + 3 couplers | `rib_832/` |
| 1190 mm | end_a + end_b (200) + 4 middles (158) + 1 centre-magnet middle (158) + 6 couplers | `rib_1190/` |

The 1190 mm rib needs 7 segments: 5 won't reach on a 220 mm bed, and with 6 a joint would land right on the centre magnet. The centre-magnet segment goes in the middle of the rib (4th of 7), which puts its magnet at 595 mm.

`rib_coupler.stl` is the same for every size.

The outside matches the original: 5.5 mm thick, 14.5 mm on one side and 13.0 mm on the other, flat face opposite the slanted face. Walls are 1.2 mm instead of 1.0 mm for a bit more strength. The inside is 0.4 mm smaller, which doesn't matter because nothing goes in it now except the couplers.

The pocket is 10.3 mm wide and 0.1 mm deeper than the magnet (3.1 mm for 3 mm magnets), on the 13.0 mm side of the rib (the face that's on top when printing). It's surrounded by a 20 mm solid section, with 2.4 mm of plastic behind a 3 mm magnet.

## Files

| File | What it is |
|---|---|
| `blind_rib.scad` | Parametric OpenSCAD source (all sizes) |
| `Makefile` | Rebuilds the STLs from the command line |
| `rib_test.stl` | 50 mm fit-test piece with one magnet pocket, plus a coupler |
| `rib_coupler.stl` | Coupler, same for every size |
| `rib_630/`, `rib_832/`, `rib_1190/` | end_a, end_b, middle (and for 1190, centre-magnet) segments |

## Printing (PETG)

- STLs are already lying on the 14.5 mm face. No supports.
- **Magnets go in after printing:** put a small drop of CA glue (superglue) or epoxy in the pocket and press the magnet in flush. Wipe off any squeeze-out.
- **Magnet orientation matters.** Put every magnet in the same way up (mark the outward face of a stack with a marker and always place the marked face out). Before your first full rib, check against an old rib pair which way they need to face so neighbouring ribs attract. Glue one, test it against an old rib, then do the rest.
- The top wall bridges about 11 mm over the hollow inside. PETG handles that fine; the inner surface doesn't need to be pretty.

## Test first

`rib_test.stl` is a 50 mm piece with one magnet pocket and open ends, plus one coupler. Print it to check:

1. The magnet presses in snugly and sits flush (`mag_clear_d`, default 0.3 mm; `pocket_extra`, default 0.1 mm).
2. The coupler slides in snugly (`coupler_clear`, default 0.15 mm per side).
3. The cross-section matches an old rib and slides into the fabric pocket.

## Building from the command line

From this folder, with OpenSCAD installed (the Makefile finds `openscad` on your PATH, or the macOS app in /Applications):

```sh
make              # all three sizes, plus the coupler and test piece
make 832          # one size: 630, 832 or 1190 (also rebuilds the coupler and test piece)
make MAG_T=2 -B   # pockets for 10 x 2 mm magnets (-B forces a rebuild of existing files)
make clean        # delete the generated STLs
```

Files only rebuild when `blind_rib.scad` has changed, so add `-B` whenever you change `MAG_T`. Use `make -j4` to build several parts at once.

## Adjusting

Open `blind_rib.scad` in OpenSCAD, change parameters at the top (or use Window > Customizer), set `size` to 630, 832 or 1190 (or 0 for a custom length) and `part` to `end_a`, `end_b`, `middle`, `center`, `coupler`, `test` or `assembly`, then render (F6) and export (F7).

| Parameter | Default | What it does |
|---|---|---|
| `size` | 832 | 630, 832 or 1190 preset, or 0 to use the `custom_` settings |
| `custom_len`, `custom_n_seg`, `custom_end_len`, `custom_center_magnet` | | For other rib lengths. The file warns you if a segment won't fit the bed or a coupler would hit a magnet. |
| `magnet_from_end` | 149.25 | Magnet centre from the rib end |
| `wall` | 1.2 | Wall thickness |
| `mag_d`, `mag_t` | 10, 3 | Magnet size. Pocket depth follows `mag_t`, so set it to 2 for 10 x 2 mm magnets. |
| `mag_clear_d` | 0.3 | Extra pocket diameter |
| `pocket_extra` | 0.1 | How far the magnet sits below the surface |
| `pocket_y` | 6.4 | Magnet centre from the flat face |
| `coupler_len` | 30 | Coupler length |
| `coupler_clear` | 0.15 | Coupler gap per side |
