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
    // Cool crescent on the shadow edge, warm highlight facing the key light.
    float rim = (1.0 - smoothstep(0.06, 0.43, n.z)) * smoothstep(0.08, 0.64, n.x + n.y * 0.36);
    cel = mix(cel, vec3(0.53, 0.92, 1.0), rim * 0.46 * brightness);
    cel += vec3(0.15, 0.104, 0.049) * smoothstep(0.93, 0.99, sun) * brightness;
    ALBEDO = cel;
}
