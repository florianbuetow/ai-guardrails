shader_type spatial;

void fragment() {
    vec2 tiles = UV * 40.0;
    vec2 edge = min(fract(tiles), 1.0 - fract(tiles));
    float line = 1.0 - smoothstep(0.015, 0.045, min(edge.x, edge.y));
    float panel = step(0.5, fract((floor(tiles.x) + floor(tiles.y)) * 0.5));
    ALBEDO = mix(vec3(0.075, 0.105, 0.14), vec3(0.096, 0.135, 0.175), panel);
    ALBEDO = mix(ALBEDO, vec3(0.16, 0.25, 0.30), line * 0.52);
    ROUGHNESS = 0.78;
    METALLIC = 0.15;
}
