// Box for coin cells, standing in a single row.
// Sizes are the nominal ones of the cell: the clearance is added to the slots.

include <modules/gridfinity_constants.scad>
use <modules/module_gridfinity_cup.scad>
use <modules/module_gridfinity_block.scad>

/* [Cell] */
cell_name = "CR2450";
cell_diameter = 24.5; // 0.1
cell_thickness = 5; // 0.1
cell_count = 5;
// Added to both the diameter and the thickness of the slots
cell_clearance = 0.05; // 0.05
// Wall between a cell and the next one
cell_gap = 1.8; // 0.1
// How deep the cells sit below the top surface. With height 2 and half_pitch, 7 leaves 1.2 mm of floor over the gaps between the pads
slot_depth = 7; // 0.1

/* [Box] */
width = [1, 0]; //0.1
depth = [1, 0]; //0.1
height = [2, 0]; //0.1
headroom = 0.8; // 0.1
half_pitch = true;
lip_style = "reduced"; // [ normal, reduced, minimum, none:not stackable ]

/* [Label] */
label_text_size = 4; // 0.1
label_text_depth = 0.6; // 0.1

/* [Quality] */
fa = 6;
fs = 0.4;

module end_of_customizer_opts() {}

$fa = fa;
$fs = fs;

// Opening of the lip on each side, measured from the outer edge of the grid
lip_margin = 2.4;

slot_diameter = cell_diameter + cell_clearance;
slot_thickness = cell_thickness + cell_clearance;

box_size = [width[0] * gf_pitch, depth[0] * gf_pitch];
top_z = height[0] * gf_zpitch - headroom;

slot_pitch = slot_thickness + cell_gap;
row_length = cell_count * slot_pitch - cell_gap;

assert(row_length <= box_size.x - 2 * lip_margin,
  "the row of cells does not fit through the lip");
assert(slot_diameter <= box_size.y - 2 * lip_margin,
  "the cell does not fit through the lip");

module slots() {
  for (i = [0:cell_count - 1])
    translate([
      box_size.x / 2 + (i - (cell_count - 1) / 2) * slot_pitch,
      box_size.y / 2,
      top_z - slot_depth + slot_diameter / 2])
    rotate([0, 90, 0])
    cylinder(d = slot_diameter, h = slot_thickness, center = true, $fn = 120);
}

module label() {
  strip = (box_size.y - slot_diameter) / 2 - lip_margin;
  translate([box_size.x / 2, lip_margin + strip / 2, top_z - label_text_depth])
  linear_extrude(label_text_depth + 1)
  text(cell_name, font = "Bitstream Vera Sans:style=Bold", size = label_text_size,
    valign = "center", halign = "center");
}

set_environment(width = width, depth = depth, height = height)
difference() {
  gridfinity_cup(
    width = width, depth = depth, height = height,
    filled_in = "enabled",
    headroom = headroom,
    label_settings = LabelSettings(labelStyle = "disabled"),
    cupBase_settings = CupBaseSettings(
      magnetSize = [0, 0],
      screwSize = [0, 0],
      halfPitch = half_pitch),
    divider_wall_removable_settings = DividerRemovableSettings(enabled = false),
    lip_settings = LipSettings(lipStyle = lip_style, lipNotch = false));

  slots();
  label();
}
