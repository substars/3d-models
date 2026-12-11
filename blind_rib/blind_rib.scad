// Modular replacement rib for a roman blind. Round 10x3 mm magnets press into open pockets (glue optional).
// All parts are modelled in print orientation: lying on the 14.5 mm face.
// X = along the rib, Y = rib height (0 = flat face), Z = rib thickness.

/* [What to render] */
part = "end_a"; // [end_a, end_b, middle, center, coupler, test, assembly]
size = 832;   // [630, 832, 1190, 0:custom]

/* [Rib section] */
H1 = 14.5;      // tall side (this face lies on the bed)
H2 = 13.0;      // short side
T  = 5.5;       // thickness (flat face width)
wall = 1.2;     // wall thickness (original is 1.0; a little thicker is stronger)

/* [Custom length (size = 0)] */
custom_len = 832;
custom_n_seg = 4;         // must be odd if custom_center_magnet is true
custom_end_len = 208;     // end segment length; middles share the rest
custom_center_magnet = false;

/* [Ends] */
magnet_from_end = 142 + 14.5/2; // magnet centre from the rib end (opening edge 142 + half of 14.5)
end_cap = 1.5;                  // closed outer end of the end segments

// Presets: [length, segments, end segment length, centre magnet]
//  630: 3 x 210
//  832: 4 x 208
// 1190: 2 ends of 200 + 5 middles of 158; the middle one carries the centre magnet
preset = size == 630  ? [630, 3, 210, false]
       : size == 832  ? [832, 4, 208, false]
       : size == 1190 ? [1190, 7, 200, true]
       : [custom_len, custom_n_seg, custom_end_len, custom_center_magnet];
rib_len = preset[0];
n_seg = preset[1];
end_len = preset[2];
center_magnet = preset[3];
mid_len = (rib_len - 2*end_len) / (n_seg - 2);

/* [Magnet pocket] */
mag_d = 10.0;
mag_t = 3.0;          // magnet thickness: 3 or 2 (pocket depth follows it)
mag_clear_d = 0.3;    // diameter clearance: 0.3 = snug press fit + glue
pocket_extra = 0.1;   // magnet sits this far below the surface
pocket_y = 6.4;       // magnet centre measured from the flat face
block_len = 20;       // solid section around the magnet

/* [Coupler] */
coupler_len = 30;
coupler_clear = 0.15; // per side; raise if couplers are too tight

$fn = 96;

pocket_d = mag_d + mag_clear_d;
pocket_depth = mag_t + pocket_extra;

// 2D section, (Y, Z): flat face at Y=0, slanted face opposite it, bed face at Z=0
module section_outer() {
    polygon([[0,0],[H1,0],[H2,T],[0,T]]);
}
module section_inner() { offset(delta=-wall) section_outer(); }

module extrude_x(len) { rotate([90,0,90]) linear_extrude(len) children(); }

module tube(len) {
    difference() {
        extrude_x(len) section_outer();
        translate([-1,0,0]) extrude_x(len+2) section_inner();
    }
}

module magnet_block(xc) {
    translate([xc-block_len/2,0,0]) extrude_x(block_len) section_outer();
}
module magnet_pocket(xc) {
    translate([xc, pocket_y, T - pocket_depth]) cylinder(d=pocket_d, h=pocket_depth + 1);
}

module end_segment() {
    difference() {
        union() {
            tube(end_len);
            extrude_x(end_cap) section_outer();
            magnet_block(magnet_from_end);
        }
        magnet_pocket(magnet_from_end);
    }
}

module middle_segment() { tube(mid_len); }

module center_segment() {
    difference() {
        union() { tube(mid_len); magnet_block(mid_len/2); }
        magnet_pocket(mid_len/2);
    }
}

// Sanity checks: couplers must not run into a magnet block, parts must fit a 220 mm bed
sock = coupler_len/2;
assert(end_len <= 220 && mid_len <= 220, "A segment is longer than 220 mm: add segments");
assert(magnet_from_end + block_len/2 <= end_len - sock, "End segment too short: coupler hits the magnet block");
assert(!center_magnet || (n_seg % 2 == 1), "Centre magnet needs an odd number of segments");
assert(!center_magnet || (mid_len/2 - block_len/2 >= sock), "Middle segment too short for a centre magnet");
echo(str("Rib ", rib_len, " mm: 2 ends of ", end_len, " mm + ", n_seg-2, " middles of ", mid_len, " mm",
         center_magnet ? " (1 is the centre-magnet part)" : "", ", ", n_seg-1, " couplers"));

module coupler() {
    // inner section shrunk by the clearance, moved down onto the bed
    c = wall + coupler_clear;
    translate([0,-c,-c]) extrude_x(coupler_len)
        offset(delta=-coupler_clear) section_inner();
}

module test_piece() {
    len = 50;
    difference() {
        union() { tube(len); magnet_block(len/2); }
        magnet_pocket(len/2);
    }
}

// end_b is the mirror image of end_a: the section is not symmetric, so a flipped end_a would not line up.
module end_segment_b() { translate([end_len,0,0]) mirror([1,0,0]) end_segment(); }

if (part == "end_a") end_segment();
else if (part == "end_b") end_segment_b();
else if (part == "middle") middle_segment();
else if (part == "center") center_segment();
else if (part == "coupler") coupler();
else if (part == "test") {
    test_piece();
    translate([0, H1 + 5, 0]) coupler();
}
else if (part == "assembly") {
    mid_index = (n_seg - 1) / 2;
    end_segment();
    for (i=[1:n_seg-2]) translate([end_len + (i-1)*mid_len,0,0])
        if (center_magnet && i == mid_index) center_segment(); else middle_segment();
    translate([rib_len - end_len,0,0]) end_segment_b();
    c = wall + coupler_clear;
    for (i=[1:n_seg-1]) color("orange")
        translate([end_len + (i-1)*mid_len - coupler_len/2, c, c]) coupler();
}
