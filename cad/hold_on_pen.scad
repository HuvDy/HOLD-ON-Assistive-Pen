/*
 * HOLD-ON Assistive Pen — parametric OpenSCAD model
 * ---------------------------------------------------
 * Ergonomic writing aid for people with cerebral palsy and other
 * conditions that affect fine motor control and grip.
 *
 *  • Tri-lobed (rounded-triangle) grip: stops the pen rolling in the hand
 *    and guides a tripod grasp; large diameter lowers the grip force needed.
 *  • Finger/thumb dimples (handed) give a repeatable hand position.
 *  • Anti-slip circumferential ribs over the grip zone.
 *  • Weight cavities for steel rods / BBs: extra mass damps tremor and
 *    involuntary movements.
 *  • Optional palm knob for a palmar (fist) grasp, with slots for a
 *    25 mm hook-and-loop strap that holds the pen to the hand.
 *  • Takes standard refills (Parker G2-style or generic 3 mm), loaded from
 *    the top; the cap/knob pusher holds the refill in place.
 *
 * Print parts:  part = "body" | "knob" | "cap" | "assembly"
 * Coordinates:  z = pen axis, writing tip at z = 0.
 *
 * Licence: CC BY 4.0 (design files) — see LICENSE-HARDWARE.md
 */

/* ============================ Parameters ============================ */

/* [Output] */
part = "assembly";        // [assembly, section, body, knob, cap]
size = "M";               // [S, M, L, custom]
hand = "right";           // [right, left]
refill = "parker";        // [parker, generic]
top = "knob";             // [knob, cap]
label = true;             // engrave "HOLD-ON" on the top flat
quality = "draft";        // [draft, final]

/* [Custom size (used when size = "custom")] */
custom_grip_d = 30;       // across the lobes, mm
custom_grip_len = 95;     // grip zone length, mm

/* [Grip] */
lobe_round_ratio = 0.40;  // lobe radius as fraction of grip radius
rib_depth = 0.6;          // anti-slip rib depth
rib_pitch = 3.0;
rib_width = 1.2;
dimple_depth = 1.8;

/* [Nose] */
tip_len = 22;             // nose cone length
tip_end_d = 9;            // nose diameter at the writing end

/* [Weights] */
weight_holes = 3;         // one per lobe
weight_d_max = 6.5;       // 6 mm steel rod or stacked 6 mm BBs
weight_depth_max = 60;

/* [Palm knob] */
knob_d = 42;
knob_h = 34;
strap_w = 26;             // 25 mm strap + clearance
strap_t = 3.2;

/* [Fit] */
clearance = 0.25;         // radial clearance for refill and pusher

/* ====================== Derived values ============================== */

$fn = quality == "final" ? 96 : 40;
SEG = quality == "final" ? 60 : 24;   // grip segments along z

grip_d   = size == "S" ? 24 : size == "M" ? 30 : size == "L" ? 36 : custom_grip_d;
grip_len = size == "S" ? 80 : size == "M" ? 95 : size == "L" ? 105 : custom_grip_len;

R  = grip_d / 2;
RR = R * lobe_round_ratio;

// Refill presets: [body_d, length, tip_cone_len, tip_hole_d, protrusion]
RF = refill == "parker" ? [6.0, 98, 8, 3.0, 2.5]
                        : [3.0, 135, 6, 2.2, 2.0];
refill_d     = RF[0];
refill_len   = RF[1];
refill_cone  = RF[2];
tip_hole_d   = RF[3];
protrusion   = RF[4];

channel_d  = refill_d + 2 * clearance;
body_len   = tip_len + grip_len;
refill_top = refill_len - protrusion;          // z of refill end when seated
shoulder_z = refill_cone - protrusion;         // z where refill body starts
pusher_len = body_len - refill_top - 0.5;      // >0 pusher, <0 need bore in top

// Weight hole sizing — keep ≥1.2 mm wall to the channel and ≥1.6 mm to the skin
w_space   = R - 1.6 - (channel_d / 2 + 1.2);
weight_d  = min(weight_d_max, w_space);
weight_r  = (channel_d / 2 + 1.2 + R - 1.6) / 2;
weight_depth = min(weight_depth_max, grip_len * 0.7);

echo(str("HOLD-ON  size=", size, " grip_d=", grip_d, " body_len=", body_len,
         " refill=", refill, " weight_d=", weight_d,
         " pusher_len=", pusher_len));
assert(weight_d >= 3, "Grip too small for weight holes; increase grip_d or set weight_holes = 0");
assert(shoulder_z > 1, "Refill cone shorter than protrusion");

/* ============================ Profiles ============================== */

// Rounded-triangle cross-section (convex), lobes at 0°, 120°, 240°.
module tri_profile(s = 1) {
    hull() for (a = [0, 120, 240])
        rotate(a) translate([(R - RR) * s, 0]) circle(r = RR * s);
}

// Distance from axis to the middle of a flat at scale s.
function flat_r(s) = ((R - RR) * 0.5 + RR) * s;

// Grip scale along the grip zone, u ∈ [0,1] from the nose end.
// Swells to full size by 35 %, holds, then tapers 10 % towards the top.
function grip_scale(u) =
    u < 0.35 ? 0.8 + 0.2 * sin(90 * u / 0.35) :
    u > 0.75 ? 1.0 - 0.10 * (u - 0.75) / 0.25 : 1.0;

module slice(z, s, h = 0.01) {
    translate([0, 0, z]) linear_extrude(h) tri_profile(s);
}

/* ============================== Body ================================ */

module grip_solid() {
    for (i = [0 : SEG - 1]) {
        u0 = i / SEG;  u1 = (i + 1) / SEG;
        hull() {
            slice(tip_len + u0 * grip_len, grip_scale(u0));
            slice(tip_len + u1 * grip_len - 0.01, grip_scale(u1));
        }
    }
}

module nose_solid() {
    hull() {
        cylinder(d = tip_end_d, h = 0.01);
        slice(tip_len, grip_scale(0));
    }
}

module ribs() {
    for (z = [tip_len + 0.08 * grip_len : rib_pitch : tip_len + 0.62 * grip_len]) {
        s = grip_scale((z - tip_len) / grip_len);
        translate([0, 0, z]) linear_extrude(rib_width, convexity = 4)
            difference() {
                offset(delta = 2) tri_profile(s);
                offset(delta = -rib_depth) tri_profile(s);
            }
    }
}

// Finger / thumb dimples on the three flats (60°, 180°, 300°).
// Right hand: thumb 180°, index 60°, middle 300°.  Left hand: index ↔ middle.
module dimples() {
    u  = 0.30;
    z  = tip_len + u * grip_len;
    s  = grip_scale(u);
    fr = flat_r(s);
    index_a  = hand == "right" ? 60 : 300;
    middle_a = hand == "right" ? 300 : 60;
    // [angle, length, width, z-offset]
    for (d = [[180, 20, 13, 3], [index_a, 18, 11, 0], [middle_a, 15, 10, -4]]) {
        // shallow ellipsoid: 6 mm radial semi-axis keeps the cup broad, not a hole
        rotate(d[0]) translate([fr + 6 - dimple_depth, 0, z + d[3]])
            scale([6, d[2] * 0.75, d[1] * 0.75]) sphere(r = 1, $fn = 32);
    }
}

module refill_channel() {
    // tip hole
    translate([0, 0, -1]) cylinder(d = tip_hole_d, h = shoulder_z + 1.01);
    // conical seat matching the refill's front cone
    translate([0, 0, shoulder_z - 2]) cylinder(d1 = tip_hole_d, d2 = channel_d, h = 2.01);
    // main bore, open at the top for loading
    translate([0, 0, shoulder_z]) cylinder(d = channel_d, h = body_len);
}

module weight_cavities() {
    if (weight_holes > 0)
        for (k = [0 : weight_holes - 1])
            rotate(k * 360 / weight_holes)
                translate([weight_r, 0, body_len - weight_depth])
                    cylinder(d = weight_d, h = weight_depth + 1);
}

module label_engrave() {
    if (label) {
        u = 0.80;
        s = grip_scale(u);
        thumb_a = 180;
        rotate(thumb_a + 120)  // flat opposite the index finger
            translate([flat_r(s) - 0.6, 0, tip_len + u * grip_len])
                rotate([90, 0, 90]) linear_extrude(2, convexity = 10)
                    rotate(90) text("HOLD-ON", size = min(5, grip_d * 0.18),
                                    halign = "center", valign = "center",
                                    font = "Liberation Sans:style=Bold");
    }
}

module body() {
    difference() {
        union() { nose_solid(); grip_solid(); }
        ribs();
        dimples();
        refill_channel();
        weight_cavities();
        label_engrave();
    }
}

/* ========================== Top parts =============================== */

// Pusher keeps the refill seated (or a bore if the refill is long).
module pusher() {
    if (pusher_len > 0.5)
        translate([0, 0, -pusher_len]) difference() {
            union() {
                cylinder(d = refill_d - 0.2, h = pusher_len + 0.01);
                // three crush ribs for a firm but removable fit
                for (a = [0, 120, 240]) rotate(a)
                    translate([refill_d / 2 - 0.2, -0.4, 4])
                        cube([clearance + 0.25, 0.8, pusher_len - 4]);
            }
            translate([0, 0, -0.01]) cylinder(d1 = refill_d - 1.2, d2 = 0, h = 1);
        }
}

// Long refills (e.g. 135 mm generic) stick out of the body: a closed sleeve
// on the top part covers the extra length. Plastic-tube refills can instead
// be trimmed at the back to (body_len + protrusion) mm for a flush fit.
module sleeve() {
    if (pusher_len < -0.5)
        cylinder(d = channel_d + 4, h = -pusher_len + 2.5);
}

module top_bore() {
    if (pusher_len < -0.5)
        translate([0, 0, -0.01]) cylinder(d = channel_d, h = -pusher_len + 1);
}

module knob() {
    s = grip_scale(1);
    difference() {
        union() {
            hull() {
                linear_extrude(0.01) tri_profile(s);
                translate([0, 0, knob_h * 0.55])
                    scale([1, 1, knob_h / knob_d]) sphere(d = knob_d);
            }
            pusher();
            sleeve();
        }
        // flatten the very top so the pen can stand upright
        translate([0, 0, knob_h * 0.55 + knob_h * 0.45 + 50]) cube(100, center = true);
        // horizontal tunnel for a hook-and-loop strap around the back of the hand
        translate([0, 0, knob_h * 0.62])
            cube([knob_d * 2, strap_w, strap_t], center = true);
        top_bore();
    }
}

module cap() {
    s = grip_scale(1);
    difference() {
        union() {
            hull() {
                linear_extrude(0.01) tri_profile(s);
                translate([0, 0, 5]) linear_extrude(0.01) offset(delta = -1.5) tri_profile(s);
            }
            pusher();
            sleeve();
        }
        top_bore();
    }
}

/* ============================== Output ============================== */

if (part == "body") {
    body();
} else if (part == "knob") {
    // print upside down on the flat top
    rotate([180, 0, 0]) knob();
} else if (part == "cap") {
    rotate([180, 0, 0]) cap();
} else if (part == "section") {
    // half-section through one weight cavity, the refill channel and pusher
    difference() {
        union() {
            color("SteelBlue") body();
            color("Orange") translate([0, 0, body_len + 0.2])
                if (top == "knob") knob(); else cap();
        }
        translate([-100, -200, -10]) cube([200, 200, 400]);
    }
} else {
    color("SteelBlue") body();
    color("Orange") translate([0, 0, body_len + 0.2])
        if (top == "knob") knob(); else cap();
}
