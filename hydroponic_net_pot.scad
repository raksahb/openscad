// Hydroponic net pot - solid sides, curved rim, large bottom hole
// Built from friend's sketch (see Obsidian note Learning/Hydroponic-Net-Pot.md)
//
//   Top view:   2-1/4" flange, 1-3/4" body, 1-3/8" hole
//   Side view:  straight solid sides, rim curved to a 2" radius
//
// All lengths in mm.

inch = 25.4;

/* [Sketch dimensions] */
flange_dia      = 2.25  * inch;  // 57.15  overall rim diameter
body_dia_top    = 1.75  * inch;  // 44.45  body outer diameter at the rim
body_dia_bottom = 1.75  * inch;  // 44.45  same as top = straight sides; smaller = taper
bottom_hole_dia = 1.375 * inch;  // 34.93  hole in the floor
rim_radius      = 2.0   * inch;  // 50.8   curvature of the rim underside
total_height    = 2.25  * inch;  // 57.15  bottom to highest point of the rim

/* [Rim shape] */
// "saddle" = wraps a pipe of radius rim_radius (pipe axis runs along X)
// "dome"   = spherical cap, same curve in every direction
// "flat"   = plain flat flange
rim_style = "saddle"; // [saddle, dome, flat]

/* [Print settings] */
wall   = 1.6;  // side wall thickness (4 perimeters at 0.4 nozzle)
floor  = 1.6;  // bottom ledge thickness
flange = 2.0;  // rim thickness

$fn = 160;
eps = 0.01;

// Centre of the rim curve, placed so the crown tops out at total_height
curve_z = total_height - flange - rim_radius;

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
        // Large hole in the floor
        translate([0, 0, -eps])
            cylinder(h = floor + 2 * eps, d = bottom_hole_dia);
    }
}

net_pot();
