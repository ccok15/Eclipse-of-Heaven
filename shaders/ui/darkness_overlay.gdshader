shader_type canvas_item;

uniform float darkness_alpha : hint_range(0.0, 1.0) = 0.96;
uniform vec2 viewport_size = vec2(1280.0, 720.0);
uniform vec2 player_screen_pos = vec2(640.0, 360.0);
uniform vec2 front_dir = vec2(1.0, 0.0);
uniform float near_radius = 72.0;
uniform float front_cone_length = 300.0;
uniform float front_cone_half_angle_cos = 0.85;

float compute_cone_visibility(vec2 dir, float dist, vec2 facing_dir, float cone_length, float cone_half_angle_cos) {
    if (cone_length <= 0.0) {
        return 0.0;
    }
    float angle_dot = dot(dir, normalize(facing_dir));
    float angle_factor = smoothstep(cone_half_angle_cos - 0.08, cone_half_angle_cos + 0.02, angle_dot);
    float dist_factor = 1.0 - smoothstep(cone_length * 0.8, cone_length, dist);
    return angle_factor * dist_factor;
}

void fragment() {
    vec2 frag_pos = SCREEN_UV * viewport_size;
    vec2 to_frag = frag_pos - player_screen_pos;
    float dist = length(to_frag);

    float near_visibility = 1.0 - smoothstep(near_radius * 0.65, near_radius, dist);

    vec2 dir = dist > 0.0001 ? normalize(to_frag) : normalize(front_dir);
    float front_visibility = compute_cone_visibility(dir, dist, front_dir, front_cone_length, front_cone_half_angle_cos);

    float visibility = max(near_visibility, front_visibility);
    float alpha = darkness_alpha * (1.0 - clamp(visibility, 0.0, 1.0));
    COLOR = vec4(0.0, 0.0, 0.0, alpha);
}
