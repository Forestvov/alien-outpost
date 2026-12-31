shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D paint : source_color, filter_linear_mipmap;
uniform float cycle = 0.0;
uniform float rank = 0.0;
uniform vec3 blast = vec3(0.0);
uniform vec3 impact = vec3(0.0);

float pool(vec2 p, vec2 center, float radius) {
    vec2 d = (p - center) / radius;
    float falloff = max(0.0, 1.0 - dot(d, d));
    return falloff * falloff;
}

void fragment() {
    vec2 p = (UV - vec2(0.5)) * vec2(1312.0, 738.0);
    vec3 base = texture(paint, UV).rgb;
    float vignette = smoothstep(0.34, 1.19, length(p / vec2(643.0, 380.0)));
    vec3 moon = mix(vec3(0.83, 0.82, 1.0), vec3(0.52, 0.73, 1.03), rank * 0.2);
    vec3 lit = base * moon * mix(vec3(1.0), vec3(0.55, 0.57, 0.74), vignette);
    // Cold reflected light from the cockpit and warm spill from the damaged engine.
    lit += vec3(0.008, 0.14, 0.18) * pool(p, vec2(77.0, 9.0), 137.0);
    lit += vec3(0.29, 0.078, 0.014) * pool(p, vec2(-118.0,-25.0), 137.0) * (0.87 + 0.13*sin(cycle*6.0));
    lit += vec3(0.56, 0.23, 0.06) * pool(p, blast.xy, 152.0) * blast.z;
    lit += vec3(0.05, 0.27, 0.24) * pool(p, impact.xy, 87.0) * impact.z;
    ALBEDO = lit;
}
