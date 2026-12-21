// HOLD-ON Assistive Pen — Parametric CAD Model v3.1 (Reconstructed)
//
// Notice: Original CAD files were lost. This is a clean v3.1 reconstructed
// OpenSCAD model based on the original ergonomic assistive pen concept
// designed to improve grip stability and writing control.
//
// Author: Anuvind P (reconstructed v3.1)

$fn = 72;

// --- Parametric Dimensions (mm) ---
total_length       = 132;   // Overall grip body length
grip_diameter      = 24;    // Enlarged palm-friendly outer diameter
tip_diameter       = 12;    // Tapered nose near writing tip
flare_diameter     = 31;    // Flared collar to prevent forward finger slip
flare_z            = 26;    // Height of slip-guard collar from tip
tail_diameter      = 17;    // Rear rest diameter
refill_bore_dia    = 4.6;   // Standard ballpoint refill clearance
refill_tip_dia     = 2.6;   // Narrowed nose aperture for ink nib
ridge_count        = 3;     // Triangular tripod grip facets
ridge_depth        = 2.4;   // Ergonomic finger-rest concavity depth
set_screw_dia      = 2.8;   // Optional M3 grub screw hole to lock refill

module outer_profile() {
    hull() {
        cylinder(h = 0.1, d = tip_diameter);
        translate([0, 0, flare_z - 6])
            cylinder(h = 6, d = flare_diameter);
        translate([0, 0, flare_z + 16])
            cylinder(h = 20, d = grip_diameter);
        translate([0, 0, total_length - 18])
            cylinder(h = 18, d = tail_diameter);
    }
}

module finger_scallops() {
    // Three softly recessed tripod scallops to guide thumb, index & middle fingers
    for (i = [0 : ridge_count - 1]) {
        rotate([0, 0, i * (360 / ridge_count)])
        translate([grip_diameter / 2 + 8.5 - ridge_depth, 0, flare_z + 24])
        scale([1, 1, 2.2])
        sphere(r = 11.5);
    }
}

module refill_channel() {
    // Narrow tip opening
    translate([0, 0, -1])
        cylinder(h = 14, d = refill_tip_dia);
    // Main refill bore
    translate([0, 0, 10])
        cylinder(h = total_length + 2, d = refill_bore_dia);
    // Tapered transition funnel inside nose
    translate([0, 0, 7])
        cylinder(h = 5, d1 = refill_tip_dia, d2 = refill_bore_dia);
}

module lock_screw_hole() {
    translate([0, 0, flare_z + 52])
    rotate([0, 90, 0])
        cylinder(h = grip_diameter, d = set_screw_dia);
}

// --- Final Assembly (v3.1) ---
difference() {
    outer_profile();
    finger_scallops();
    refill_channel();
    lock_screw_hole();
}
