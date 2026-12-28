shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

// The mesh stores pigment and a coarse local light band in vertex color.
void fragment() {
    vec3 n = normalize(NORMAL);
    if (n.z < 0.0) n = -n;
    float sun = dot(n, normalize(vec3(-0.56, 0.79, 0.38)));
    vec3 pigment = COLOR.rgb;
    vec3 shade = pigment * vec3(0.69, 0.65, 0.84) + vec3(0.035, 0.012, 0.054);
    vec3 mid = mix(shade, pigment, 0.65);
    vec3 cel = mix(shade, mid, step(-0.21, sun));
    cel = mix(cel, pigment, step(0.32, sun));
    float brightness = max(max(pigment.r, pigment.g), pigment.b);
    cel += vec3(0.07, 0.06, 0.025) * step(0.87, sun) * step(0.62, brightness);
    ALBEDO = cel;
}
