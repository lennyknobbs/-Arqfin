# Print-in-place clicker

A fidget clicker you print in one piece: no supports, no screws, springs or
glue. It comes off the bed ready to click.

![Top view](top-view.png)

## How it works

- The **pad** sticks out of the top edge. It sits on the end of a long, thin
  **lever beam**, which acts as the return spring.
- Press the pad and a small tooth on it rides over a tooth on the thin
  **pawl** spring. The pawl snaps back: *click*.
- Let go and the beam springs the pad back up. The teeth pass again: *clack*.
- A **stop block** under the pad keeps you from bending the beam too far.
- The loop on the left takes a keyring or lanyard.

Size: 80 × 40 × 10 mm, about 13 cm³ (16 g of PLA).

## Files

| File | What it is |
|------|------------|
| `clicker.stl`  | Ready to slice |
| `clicker.scad` | Parametric OpenSCAD source: change the numbers and re-export |
| `preview.png`, `top-view.png` | Renders |

## Print settings

| Setting | Value |
|---------|-------|
| Material | **PETG** is best (it bends without tiring). PLA works but the springs wear out sooner. |
| Orientation | Flat, as exported (10 mm tall). |
| Supports | None |
| Layer height | 0.2 mm |
| Walls / perimeters | 3 or more (the pawl is 0.8 mm and prints as 2 lines on a 0.4 mm nozzle) |
| Infill | 100% recommended (the frame is solid-ish anyway) |
| First layer | Turn on **elephant-foot compensation** (≈0.15 mm), or the first layer can weld the moving parts to the frame |
| Brim | None. A brim would fuse the moving parts. |

After printing, flex the pad a few times. If a moving part is stuck at the
bottom edge, run a blade along the gap.

## Tuning

Open `clicker.scad` in OpenSCAD (the Customizer panel lists every setting),
then **Render (F6)** and **Export STL**.

| Problem | Fix |
|---------|-----|
| Parts fused together | `gap` = 0.5–0.6 |
| Pad stays down / doesn't return | thicker `beam_t` (2.2–2.4) or thinner `pawl_t` |
| Click too weak | bigger `tooth_h` (1.2) or steeper `tooth_angle` (45) |
| Too stiff to press | thinner `beam_t` (1.8) or shallower `tooth_angle` (35) |
| Pawl snapped | `pawl_t` = 1.0, or print in PETG |

`tooth_h` must stay larger than `gap` (the model refuses to render if it isn't),
or the teeth won't overlap and there's no click.

## Checked before release

The 2D layout was checked with a simple rigid-lever model:

- one connected part; every gap between moving and fixed parts is ≥ 0.45 mm
- the pawl bends about 0.5 mm at about 1.2 mm of pad travel, then snaps free by about 2 mm
- the pad meets the stop at 3 mm, and nothing else rubs on the way down

I haven't printed and tested it, so the spring stiffness may need one round
of tuning from the table above.
