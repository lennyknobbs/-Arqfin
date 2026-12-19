// =====================================================================
//  Print-in-place flexure clicker (fidget clicker) — one part, no supports,
//  no hardware, no assembly.
//
//  How it works (top view, the part prints flat on the bed):
//
//     +--------------------------------------[ PAD ]--------+
//     |                                      |     |        |
//     |  ====== flexure lever beam ==========|     |>  <|   |
//     |                                      |     | pawl   |
//     |                                      +-----+  |     |
//     |                                       [stop]  |     |
//     +-----------------------------------------------------+
//
//  Press the PAD (it sticks out of the top edge). The lever beam bends,
//  the tooth on the pad rides over the tooth on the thin PAWL spring,
//  the pawl snaps back = CLICK. Let go: the beam springs the pad back up,
//  the teeth pass again = CLACK. The stop block keeps the beam from being
//  over-bent.
//
//  All dimensions in mm. Every gap between moving and fixed parts is
//  `gap`; raise it if parts come off the bed fused together.
// =====================================================================

/* [Overall] */
height       = 10;    // part thickness (Z), i.e. how tall it prints
frame_len    = 72;    // outer length (X)
frame_depth  = 36;    // outer depth (Y)
wall         = 4;     // frame wall thickness
corner_r     = 4;     // outer corner radius
lanyard      = true;  // add a keyring / lanyard loop

/* [Clearances] */
gap          = 0.45;  // gap between moving and fixed geometry (XY)

/* [Lever (return spring)] */
beam_t       = 2.0;   // lever beam thickness: thicker = stiffer, stronger return
beam_y       = 22;    // beam centre line (Y)
pad_x        = 46;    // where the beam meets the pad (X)
pad_w        = 14;    // pad width (X)
pad_bottom   = 12;    // pad lower edge (Y)
pad_proud    = 4;     // how far the pad sticks out above the frame
travel       = 3.0;   // pad travel before it hits the stop
opening_clr  = 1.0;   // side clearance where the pad passes the top wall

/* [Click (pawl + teeth)] */
pawl_t       = 0.8;   // pawl spring thickness: 2 perimeters on a 0.4 nozzle
tooth_h      = 1.0;   // tooth height (how far each tooth sticks out)
tooth_angle  = 40;    // flank angle from the travel direction (deg):
                      // lower = lighter, softer click; higher = harder click

$fn = 48;

// ---------------- derived ----------------
in_x0 = wall;               in_x1 = frame_len - wall;
in_y0 = wall;               in_y1 = frame_depth - wall;
pad_r = pad_x + pad_w;      // pad right face (X)
run   = tooth_h / tan(tooth_angle);              // tooth half-length along Y
over  = tooth_h - gap;                           // tooth overlap in X
d0    = over / tan(tooth_angle) + gap / sin(tooth_angle); // rest tip offset
pawl_x  = pad_r + tooth_h + gap;                 // pawl left face (X)
pawl_ty = beam_y - d0;                           // pawl tooth tip (Y)
pawl_top = pawl_ty + run + 1.5;
stop_top = pad_bottom - travel;

assert(over > 0.3, "tooth_h too small for this gap: no click overlap");
assert(pawl_x + pawl_t + 2 < in_x1, "no room for the pawl: widen frame_len");
assert(stop_top > in_y0 + 1, "travel too large for pad_bottom");

module rrect(x0, y0, x1, y1, r) {
    translate([x0 + r, y0 + r]) offset(r = r) square([x1 - x0 - 2*r, y1 - y0 - 2*r]);
}

// Fixed frame (outer ring with a slot for the pad, stop block, lanyard loop)
module frame2d() {
    difference() {
        union() {
            rrect(0, 0, frame_len, frame_depth, corner_r);
            if (lanyard) translate([-2, frame_depth/2]) circle(r = 6);
        }
        translate([in_x0, in_y0]) square([in_x1 - in_x0, in_y1 - in_y0]);
        // slot in the top wall for the pad
        translate([pad_x - opening_clr, in_y1 - 1])
            square([pad_w + 2*opening_clr, wall + 2]);
        if (lanyard) translate([-2, frame_depth/2]) circle(r = 2.6);
    }
    // travel stop under the pad
    translate([pad_x + 2, in_y0 - 0.01]) square([pad_w - 4, stop_top - in_y0 + 0.01]);
}

// Moving lever: flexure beam + pad + pad tooth
module lever2d() {
    // beam, with small root fillets so it does not crack at the wall
    translate([in_x0 - 0.01, beam_y - beam_t/2]) square([pad_x - in_x0 + 0.02, beam_t]);
    for (s = [-1, 1]) fillet(in_x0, beam_y + s*beam_t/2, s, 1.2);
    // pad (rounded thumb end)
    hull() {
        translate([pad_x, pad_bottom]) square([pad_w, 1]);
        translate([pad_x + 2, frame_depth + pad_proud - 2]) circle(r = 2);
        translate([pad_r - 2, frame_depth + pad_proud - 2]) circle(r = 2);
    }
    // pad tooth (points +X)
    polygon([[pad_r - 0.01, beam_y - run], [pad_r + tooth_h, beam_y], [pad_r - 0.01, beam_y + run]]);
}

// Pawl: thin spring rising from the bottom wall, tooth points -X
module pawl2d() {
    translate([pawl_x, in_y0 - 0.01]) square([pawl_t, pawl_top - in_y0 + 0.01]);
    polygon([[pawl_x + 0.01, pawl_ty - run], [pawl_x - tooth_h, pawl_ty], [pawl_x + 0.01, pawl_ty + run]]);
    // root fillets
    fillet_v(pawl_x, in_y0, -1, 1.2);
    fillet_v(pawl_x + pawl_t, in_y0, 1, 1.2);
}

// concave fillet where a horizontal beam meets a vertical wall at x=wx
module fillet(wx, wy, side, r) {
    difference() {
        translate([wx, side > 0 ? wy : wy - r]) square([r, r]);
        translate([wx + r, wy + side*r]) circle(r = r);
    }
}
// concave fillet where a vertical beam meets a horizontal wall at y=wy
module fillet_v(wx, wy, side, r) {
    difference() {
        translate([side > 0 ? wx : wx - r, wy]) square([r, r]);
        translate([wx + side*r, wy + r]) circle(r = r);
    }
}

module clicker2d() { union() { frame2d(); lever2d(); pawl2d(); } }

// `part` lets the build script export individual 2D layers for checking
part = "all";
if (part == "frame2d") frame2d();
else if (part == "lever2d") lever2d();
else if (part == "pawl2d") pawl2d();
else if (part == "profile") clicker2d();
else linear_extrude(height = height) clicker2d();
