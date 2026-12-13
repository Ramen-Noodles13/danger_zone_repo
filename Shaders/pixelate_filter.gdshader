shader_type canvas_item;
render_mode unshaded;

uniform int pixel_size = 4;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest, repeat_disable;

void fragment() {
    float size = float(pixel_size);
    vec2 block = floor(FRAGCOORD.xy / size);
    vec2 centre_pixel = floor((block + 0.5) * size);
    vec2 uv = (centre_pixel + 0.5) * SCREEN_PIXEL_SIZE;
    
    // Sample the screen and force alpha to 1.0
    vec3 rgb = textureLod(screen_texture, uv, 0.0).rgb;
    COLOR = vec4(rgb, 1.0);
}   
