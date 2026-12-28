// Box with the north and east walls only. Four of them, each turned by 90
// degrees, hold an object that is not gridfinity at its corners.

include <modules/gridfinity_constants.scad>
use <modules/module_gridfinity_cup.scad>
use <modules/module_gridfinity_block.scad>

/* [Corner] */
width = [1, 0]; //0.1
depth = [1, 0]; //0.1
height = [3, 0]; //0.1
// 0: the default of the library, 0.95 mm below a height of 8
wall_thickness = 0; // 0.05
lip_style = "reduced_double"; // [ normal, reduced, reduced_double, minimum, none:not stackable ]


/* [Quality] */
fa = 6;
fs = 0.4;

module end_of_customizer_opts() {}

$fa = fa;
$fs = fs;

// Where the feet end and the floor begins
base_height = 5;

module box(width, depth) {
  gridfinity_cup(
    width = width, depth = depth, height = height,
    wall_thickness = wall_thickness,
    label_settings = LabelSettings(labelStyle = "disabled"),
    fingerslide = "none",
    cupBase_settings = CupBaseSettings(
      magnetSize = [0, 0],
      screwSize = [0, 0],
      cavityFloorRadius = 0,
      halfPitch = true),
    divider_wall_removable_settings = DividerRemovableSettings(enabled = false),
    lip_settings = LipSettings(lipStyle = lip_style, lipNotch = false));
}

module feet() {
  intersection() {
    box(width, depth);
    translate([-1, -1, -1])
    cube([width[0] * gf_pitch + 2, depth[0] * gf_pitch + 2, base_height + 1.1]);
  }
}

// The north-east corner of a box one cell larger towards south and west: there
// the walls run straight to the edge of the cell, and meet those of the next
// piece. The south-west corner has no walls, so it is rounded like the feet.
module floor_and_walls() {
  edge = gf_tolerance / 2;
  intersection() {
    translate([-gf_pitch, -gf_pitch, 0])
    box([width[0] + 1, 0], [depth[0] + 1, 0]);
    translate([edge, edge, base_height])
    linear_extrude((height[0] + 1) * gf_zpitch)
    hull() {
      translate([gf_cup_corner_radius, gf_cup_corner_radius])
      circle(gf_cup_corner_radius);
      translate([gf_cup_corner_radius, 0])
      square([width[0] * gf_pitch, depth[0] * gf_pitch]);
      translate([0, gf_cup_corner_radius])
      square([width[0] * gf_pitch, depth[0] * gf_pitch]);
    }
  }
}

set_environment(width = width, depth = depth, height = height)
union() {
  feet();
  floor_and_walls();
}
