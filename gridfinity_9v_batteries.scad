// Box for 9V batteries (6LR61, 6LP3146, PP3), standing upright.

include <modules/gridfinity_constants.scad>
use <modules/module_gridfinity_cup.scad>
use <modules/module_gridfinity_block.scad>

/* [Battery] */
// Maximum size in the standard: measure yours
battery_width = 26.5; // 0.1
battery_thickness = 17.5; // 0.1
// Added to both sides of the slots
battery_clearance = 0.05; // 0.05
// Wall between a battery and the next one
battery_gap = 1.6; // 0.1
slot_depth = 14; // 0.1

/* [Box] */
layout = "1x2"; // [1x2:1x2 - 4 batteries, 2x2:2x2 - 10 batteries]
height = [3, 0]; //0.1
headroom = 0.8; // 0.1
half_pitch = true;
lip_style = "reduced"; // [ normal, reduced, minimum, none:not stackable ]

/* [Label] */
label_voltage = "9V";
label_code = "6LR61";
label_text_size = 3; // 0.1
// Distance between the text and the slots
label_gap = 1.5; // 0.1
label_text_depth = 0.6; // 0.1

/* [Quality] */
fa = 6;
fs = 0.4;

module end_of_customizer_opts() {}

$fa = fa;
$fs = fs;

// Opening of a spacer stacked on the box, measured from the outer edge of the grid
spacer_margin = 3.5;

slot_width = battery_width + battery_clearance;
slot_thickness = battery_thickness + battery_clearance;

// Rows from front to back: [number of batteries, wide side along x]
rows = layout == "1x2"
  ? [[1, true], [1, true], [1, true], [1, true]]
  : [[2, true], [4, false], [4, false]];

width = [layout == "1x2" ? 1 : 2, 0];
depth = [2, 0];
box_size = [width[0] * gf_pitch, depth[0] * gf_pitch];
top_z = height[0] * gf_zpitch - headroom;

function slot_size(row) = row[1] ? [slot_width, slot_thickness] : [slot_thickness, slot_width];
function row_length(row) = row[0] * (slot_size(row).x + battery_gap) - battery_gap;
function rows_depth(n) = n == 0 ? 0 : rows_depth(n - 1) + slot_size(rows[n - 1]).y + battery_gap;

total_depth = rows_depth(len(rows)) - battery_gap;
front_y = (box_size.y - total_depth) / 2;

assert(max([for (row = rows) row_length(row)]) <= box_size.x - 2 * spacer_margin,
  "the batteries do not fit through a spacer: rows too long");
assert(total_depth <= box_size.y - 2 * spacer_margin,
  "the batteries do not fit through a spacer: too many rows");

module slots() {
  for (r = [0:len(rows) - 1], i = [0:rows[r][0] - 1])
    translate([
      (box_size.x - row_length(rows[r])) / 2 + i * (slot_size(rows[r]).x + battery_gap),
      front_y + rows_depth(r),
      top_z - slot_depth])
    cube([slot_size(rows[r]).x, slot_size(rows[r]).y, slot_depth + 50]);
}

// On the left side, read from the left: on one line along the box, or on two
// lines beside the front row when that leaves enough room
module label() {
  strip = (box_size.x - row_length(rows[0])) / 2;
  lines = layout == "1x2"
    ? [str(label_voltage, " ", label_code)]
    : [label_voltage, label_code];
  y = layout == "1x2" ? box_size.y / 2 : front_y + slot_size(rows[0]).y / 2;
  line_height = label_text_size * 1.5;
  text_height = label_text_size + (len(lines) - 1) * line_height;

  translate([strip - label_gap - text_height / 2, y, top_z - label_text_depth])
  rotate([0, 0, 90])
  linear_extrude(label_text_depth + 1)
  for (i = [0:len(lines) - 1])
    translate([0, ((len(lines) - 1) / 2 - i) * line_height])
    text(lines[i], font = "Bitstream Vera Sans:style=Bold", size = label_text_size,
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
