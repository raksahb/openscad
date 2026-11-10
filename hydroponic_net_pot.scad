// Hydroponic net pot - slotted sides, curved saddle rim, open bottom hole
// Built from friend's sketch (see Obsidian note Learning/Hydroponic-Net-Pot.md)
//
//   Rim:   2-1/4" flange curved to a 2" radius (friend's sketch)
//   Body:  store-bought pot - 1.85" top, 1.18" bottom, 1.97" tall, slotted sides
//
// All lengths in mm.

inch = 25.4;

/* [Rim - from friend's sketch] */
flange_dia      = 2.25  * inch;  // 57.15  overall rim diameter
rim_radius      = 2.0   * inch;  // 50.8   curvature of the rim underside

/* [Body - from the store-bought pot] */
body_dia_top    = 1.85  * inch;  // 46.99  body outer diameter just under the rim
body_dia_bottom = 1.18  * inch;  // 29.97  body outer diameter at the bottom
total_height    = 1.97  * inch;  // 50.04  bottom to highest point of the rim

/* [Bottom hole] */
// Sketch asks for 1-3/8" (34.93), which is wider than this pot's bottom,
// so the hole is capped to leave a ledge of at least `min_ledge`.
bottom_hole_wanted = 1.375 * inch;
min_ledge          = 1.5;

/* [Rim shape] */
// "saddle" = wraps a pipe of radius rim_radius (pipe axis runs along X)
// "dome"   = spherical cap, same curve in every direction
// "flat"   = plain flat flange
rim_style = "saddle"; // [saddle, dome, flat]

/* [Side mesh] */
side_slots    = true;  // false = solid sides
slot_count    = 16;    // number of vertical slots around the pot
slot_fraction = 0.5;   // share of the circumference that is open (0-1)
top_band      = 4;     // solid band under the rim
bottom_band   = 3;     // solid band above the floor
mid_band      = 2.5;   // solid ring halfway up (0 = none)

/* [Print settings] */
wall   = 1.6;  // side wall thickness (4 perimeters at 0.4 nozzle)
floor  = 1.6;  // bottom ledge thickness
flange = 2.0;  // rim thickness

$fn = 160;
eps = 0.01;

bottom_hole_dia = min(bottom_hole_wanted, body_dia_bottom - 2 * wall - 2 * min_ledge);
echo(bottom_hole_dia = bottom_hole_dia);

// Centre of the rim curve, placed so the crown tops out at total_height
curve_z = total_height - flange - rim_radius;

// Lowest height at which the rim underside meets the body
rim_low = rim_style == "flat"
    ? total_height - flange
    : curve_z + sqrt(pow(rim_radius, 2) - pow(body_dia_top / 2, 2));

slot_z0 = floor + bottom_band;
slot_z1 = rim_low - top_band;

// Solid of the given radius that the rim is carved from
module rim_curve(r) {
    if (rim_style == "saddle")
        translate([0, 0, curve_z]) rotate([0, 90, 0])
            cylinder(h = flange_dia * 2, r = r, center = true);
    else if (rim_style == "dome")
        translate([0, 0, curve_z]) sphere(r = r);
    else
        translate([0, 0, total_height - flange - r])
            cylinder(h = r, r = flange_dia);
}

// Vertical slots through the side wall, interrupted by the mid ring
module side_slots() {
    a = 360 / slot_count * slot_fraction;
    L = flange_dia;
    difference() {
        for (i = [0 : slot_count - 1])
            rotate([0, 0, i * 360 / slot_count])
                translate([0, 0, slot_z0])
                    linear_extrude(slot_z1 - slot_z0)
                        polygon([[0, 0],
                                 [L * cos(a / 2), -L * sin(a / 2)],
                                 [L * cos(a / 2),  L * sin(a / 2)]]);
        if (mid_band > 0)
            translate([0, 0, (slot_z0 + slot_z1 - mid_band) / 2])
                cylinder(h = mid_band, d = flange_dia * 3);
    }
}

module net_pot() {
    difference() {
        union() {
            // Body, trimmed to the top surface of the rim
            intersection() {
                cylinder(h = total_height, d1 = body_dia_bottom, d2 = body_dia_top);
                rim_curve(rim_radius + flange);
            }
            // Rim: a shell of thickness `flange`, clipped to the flange diameter
            intersection() {
                difference() {
                    rim_curve(rim_radius + flange);
                    rim_curve(rim_radius);
                }
                translate([0, 0, total_height / 2])
                    cylinder(h = total_height, d = flange_dia);
            }
        }
        // Inside of the pot (follows the outer wall)
        translate([0, 0, floor])
            cylinder(h = total_height,
                     d1 = body_dia_bottom - 2 * wall,
                     d2 = body_dia_top - 2 * wall);
        if (side_slots) side_slots();
        // Large hole in the floor
        translate([0, 0, -eps])
            cylinder(h = floor + 2 * eps, d = bottom_hole_dia);
    }
}

net_pot();
