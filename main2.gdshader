shader_type canvas_item;

uniform float speed = 0.1;
uniform float density = 0.6;
uniform float scale = 2.5;
uniform vec4 fog_color;

void fragment() {
    vec2 uv = SCREEN_UV * scale;

    uv.x += TIME * speed * 0.2;
    uv.y += TIME * speed * 0.1;

    float noise = fract(sin(dot(uv, vec2(12.9898,78.233))) * 43758.5453);

    float fog = smoothstep(0.4, 0.7, noise);

    COLOR = mix(vec4(0.0, 0.0, 0.0, 0.0), fog_color, fog * density);
}
