shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 water_color : source_color = vec4(0.02, 0.15, 0.35, 0.85);
uniform float wave_height = 0.15;
uniform float wave_speed = 1.2;
uniform float wave_freq = 3.0;

void vertex() {
    float w = sin(VERTEX.x * wave_freq + TIME * wave_speed) * wave_height
            + cos(VERTEX.z * wave_freq * 0.7 + TIME * wave_speed * 0.8) * wave_height * 0.5;
    VERTEX.y += w;
    NORMAL = normalize(vec3(-wave_height * wave_freq * cos(VERTEX.x * wave_freq + TIME * wave_speed),
                            1.0,
                            -wave_height * wave_freq * 0.7 * sin(VERTEX.z * wave_freq * 0.7 + TIME * wave_speed * 0.8)));
}

void fragment() {
    float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
    ALBEDO = water_color.rgb;
    ALPHA = water_color.a + fresnel * 0.2;
    ROUGHNESS = 0.1;
    METALLIC = 0.0;
}