shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform bool terrain = false;
varying vec3 local_point;

float grain(vec2 p) {
    vec3 n = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    n += dot(n, n.yzx + 33.33);
    return fract((n.x + n.y) * n.z);
}

float dust(vec2 p) {
    vec2 i = floor(p);
    vec2 t = smoothstep(vec2(0), vec2(1), fract(p));
    return mix(mix(grain(i), grain(i + vec2(1,0)), t.x),
        mix(grain(i + vec2(0,1)), grain(i + vec2(1,1)), t.x), t.y);
}

void vertex() {
    local_point = VERTEX;
}

void fragment() {
    vec3 face = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
    NORMAL = face.z < 0.0 ? -face : face;
    vec2 p = local_point.xz + local_point.y * vec2(0.37, 0.74);
    vec3 paint = COLOR.rgb;
    float grit = grain(floor(p * 0.83));
    float high = max(max(paint.r, paint.g), paint.b);
    if (terrain) {
        float silt = dust(p * 0.014) * 0.5 + dust(p * 0.055) * 0.32 + dust(p * 0.185) * 0.18;
        float strata = abs(fract(3.0 * silt + p.y * 0.004) - 0.5);
        paint *= 0.59 + silt * 0.70 + (grit - 0.5) * 0.18;
        paint += vec3(0.085, 0.054, 0.016) * smoothstep(0.48, 0.84, silt);
        paint *= 1.0 - 0.15 * (1.0 - smoothstep(0.0, 0.064, strata));
        paint *= 1.1 - smoothstep(280.0, 940.0, length(p)) * 0.43;
    } else {
        float scuff = dust(p * 0.38 + local_point.y * 0.7);
        paint *= 0.94 + 0.10 * grit;
        paint *= 1.0 - 0.25 * smoothstep(0.68, 0.85, scuff);
        paint *= mix(0.54, 1.0, smoothstep(0.0, 11.0, local_point.y));
    }
    float luminous = smoothstep(0.8, 1.0, high);
    ALBEDO = paint;
    EMISSION = paint * (vec3(0.42, 0.46, 0.62) + luminous * 0.28);
    ROUGHNESS = 1.0;
}
