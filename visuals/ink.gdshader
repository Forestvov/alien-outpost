shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float span = 4000.0;

void vertex() {
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// A single ink pass for the entire orthographic scene. With reversed Z the
// nearer sample is larger. Draw on the far side to keep fine features intact.
void fragment() {
    vec2 dx = vec2(1.0 / VIEWPORT_SIZE.x, 0.0);
    vec2 dy = vec2(0.0, 1.0 / VIEWPORT_SIZE.y);
    float center = texture(scene_depth, SCREEN_UV).r;
    float near_x = max(texture(scene_depth, SCREEN_UV + dx).r, texture(scene_depth, SCREEN_UV - dx).r);
    float near_y = max(texture(scene_depth, SCREEN_UV + dy).r, texture(scene_depth, SCREEN_UV - dy).r);
    float jump = (max(near_x, near_y) - center) * span * VIEWPORT_SIZE.y / 720.0;
    ALBEDO = vec3(0.098, 0.055, 0.156);
    ALPHA = smoothstep(3.9, 8.0, jump) * 0.96;
}
