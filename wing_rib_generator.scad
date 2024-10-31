include <BOSL2/std.scad>
include <openscad-airfoil/n/naca662415.scad>

function to_line_segments(point_list) = [for (i=[0:len(point_list)-2]) [point_list[i], point_list[i+1]]];
function filter_out_non_lines(line_segments) = [ for ( segment = line_segments ) if ( segment[1] - segment[0] != [0,0]) segment];

function get_path_intersections_with_ray(point_list, ray) = [for (segment = filter_out_non_lines(to_line_segments(point_list))) if (line_intersection(segment, ray, [true, true], [false, false]) != undef) line_intersection(segment, ray, [true, true], [false, false])];


af_vec_path   = airfoil_NACA662415_path ();
echo([0,0] - [0,0]);
ray = [[20, 0], [21, 1]];
intersections = get_path_intersections_with_ray(af_vec_path, ray);
for (is = intersections) {
    translate(is)color("Red")sphere(1);
}

difference(){
    polygon(af_vec_path);
    intersection(){
        difference(){
            polygon(af_vec_path);
            offset(-1)polygon(af_vec_path);
        }
        translate([0,-5])square(20, 20, center=false);
    }
}