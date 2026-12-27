// Bottomless box: it goes on top of a box whose content sticks out,
// so that another one can be stacked above.

include <modules/gridfinity_constants.scad>
use <modules/module_gridfinity_cup.scad>
use <modules/module_gridfinity_block.scad>

/* [Spacer] */
// 1x1x3 for the CR2450 box, 1x2x5 or 2x2x5 for the 9V one
width = [1, 0]; //0.1
depth = [2, 0]; //0.1
height = [5, 0]; //0.1
half_pitch = true;
lip_style = "reduced"; // [ normal, reduced, minimum, none:not stackable ]

/* [Quality] */
fa = 6;
fs = 0.4;

module end_of_customizer_opts() {}

$fa = fa;
$fs = fs;

set_environment(width = width, depth = depth, height = height)
gridfinity_cup(
  width = width, depth = depth, height = height,
  label_settings = LabelSettings(labelStyle = "disabled"),
  fingerslide = "none",
  cupBase_settings = CupBaseSettings(
    magnetSize = [0, 0],
    screwSize = [0, 0],
    efficientFloor = "on",
    halfPitch = half_pitch,
    spacer = true),
  divider_wall_removable_settings = DividerRemovableSettings(enabled = false),
  lip_settings = LipSettings(lipStyle = lip_style, lipNotch = false));
