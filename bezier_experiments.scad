// An aircraft design for beginners of the hobby that has
// lots of internal volume for batteries, computers and sensors
// Pusher propeller, so that the front of the aircraft is free for
// sensors, cameras and access hatches

include <BOSL2/std.scad>
include <BOSL2/beziers.scad>
include <BOSL2/std.scad>

// flatten list
function flatten(l) = [ for (a = l) for (b = a) b ] ;
// the profile is given in % of cord length to % thickness, so to get a desired
// airfoil, the result still needs to be scaled.
function scale_profile(points, unscaled_factor, target_length, target_height) =
    [ for (point = points) [point[0] / unscaled_factor * target_length, point[1] / unscaled_factor * target_height] ];

// split a bezpath into individual bezier splines that are fully defined
function split_bezpath_into_splines(path, N) =
    assert(len(path) % N == 1, "Length of bezpath % N has to be = 1")
    [ for (i = [0:1:floor(len(path)/N)-1]) [for (j = [0:N]) path[i*N+j]]];

// Test for the bezpath function given the fuselage profile
//debug_bezier(split_bezpath_into_splines(scale_profile(fuselage_profile_1, 100, fuselage_length, fuselage_height), N=4)[0], N=4);

// for a bezier spline path get the coordinates of all points that intersect 
// with a given line
// (the line is represented as pair of 2D points), the bezpath as list of control
// points of the bezier path and N is the degree of each individual spline
function bezpath_get_intersection_coordinates(bezpath, N, line) = 
    flatten([ for (spline = split_bezpath_into_splines(bezpath, N))
        bezier_points(spline,bezier_line_intersection(spline, line))]);

function generate_struts_inside_profile(bez_profile, strut_angle, startx, stopx) = 1;

function intersection_vector(start_point, angle, ivl, direction) = 
    let( iv_angle = direction == "up" ? 270 + angle/2 : 90 - angle/2 )
    [start_point, start_point + [cos(iv_angle), sin(iv_angle)] * ivl];
    
// given a point that is the intersection between the a vector and the "top side" of the airfoil, calculate the next grid point
// on the bottom side of the airfoil
function next_grid_point_below(bezier_profile, bezier_degree, start_point, angle, ivl) =
    let (points = bezpath_get_intersection_coordinates(bezier_profile, bezier_degree, intersection_vector(start_point, angle, ivl, "down")))2 point[0].x > point;

// same as the function above but calculating the top side point from the bottom side point
function next_grid_point_above(bezier_profile, bezier_degree, start_point, angle, ivl) = 
    bezpath_get_intersection_coordinates(bezier_profile, bezier_degree, [start_point, start_point + [cos(90 - angle/2), sin(90 - angle/2)] * ivl])[1];

// calculate the length of the vector used to calculate intersections with the profile 
function ivl_from_max_profile_thickness(max_profile_thickness, angle) = (max_profile_thickness+10)/sin(90-angle/2);

function recursive_grid_point_below(bezier_profile, bezier_degree, start_point, angle, ivl, count) = 
    let (next_point = next_grid_point_below(bezier_profile, bezier_degree, start_point, angle, ivl))
    count > 0 ? 
        concat( 
            recursive_next_grid_point_above(bezier_profile, bezier_degree, next_point, angle, ivl, count - 1),
            next_point
        )
        : [start_point];

function recursive_grid_point_above(bezier_profile, bezier_degree, start_point, angle, ivl, count) = 
    let (next_point = next_grid_point_above(bezier_profile, bezier_degree, start_point, angle, ivl))
    count > 0 ?
        concat(
            recursive_next_grid_point_below(bezier_profile, bezier_degree, next_point, angle, ivl, count - 1),
            next_point
        ) 
        : [ start_point];
    
// Definitions for the fuselage
wing_span = 100;
fuselage_length = 300;
fuselage_width = 100;
fuselage_height = 50;

// The center section of the fuselage
fuselage_profile_1 = [[100, 80], [75, 0], [69, 0], [0, -10], [0, 30], [0,45], [10,80], [30, 100], [50, 100], [70, 100], [80, 100], [90, 95], [100,80]];
scaled_fuselage_profile_1 = scale_profile(fuselage_profile_1, 100, fuselage_length, fuselage_height);

// show the intersection points between a vertical line and the profile
vertical_line = [[40,0],[40,100]];
intersections = bezpath_get_intersection_coordinates(scaled_fuselage_profile_1, 4, vertical_line);
//echo(intersections);
for (point = intersections) {
    translate(point)color("Red")sphere(2);
}

angle = 50;
start_point = intersections[1];
intersection_vector_length = 100;
intersection_vector = [start_point, start_point + [cos(270 + angle/2), sin(270 + angle/2)]*intersection_vector_length];
//next_point = bezpath_get_intersection_coordinates(scaled_fuselage_profile_1, 4, intersection_vector)[0];
next_point = next_grid_point_below(scaled_fuselage_profile_1, 4, start_point, 50, 100);
point_after_that = next_grid_point_above(scaled_fuselage_profile_1, 4, next_point, 50, 100);
paat = next_grid_point_below(scaled_fuselage_profile_1, 4, point_after_that, 50, 100);
echo(next_point);
iv2 = [start_point + [cos(90 - angle/2), sin(90 - angle/2)] * 100, start_point];
color("Blue")stroke(iv2);
translate(next_point)color("Red")sphere(2);
translate(point_after_that)color("Red")sphere(2);
translate(paat)color("Red")sphere(2);
polygon(bezpath_curve(scaled_fuselage_profile_1, N=4, splinesteps=40));
ipoints = recursive_grid_point_below(scaled_fuselage_profile_1, 4, start_point, angle, 100, 5);
echo(ipoints);