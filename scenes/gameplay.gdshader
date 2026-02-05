shader_type canvas_item;

uniform float speed : hint_range(0.0, 1.0) = 0.1;
uniform float scale : hint_range(0.5, 5.0) = 2.5;
uniform float density : hint_range(0.0, 1.0) = 0.25;
uniform sampler2D noise_tex;

void fragment() {
    vec2 uv = UV * scale;
    uv.x += TIME * speed * 0.5;
    uv.y += sin(TIME * 0.1) * 0.1; // subtle floaty motion

    float noise_value = texture(noise_tex, uv).r;

    // pastel-like fog
    vec3 fog_color = vec3(1.0, 1.0, 0.95); // soft cream-white
    COLOR = vec4(fog_color, noise_value * density);
}
