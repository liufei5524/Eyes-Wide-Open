shader_type canvas_item;

uniform vec2 player_world_pos;
uniform float view_radius = 350.0;
uniform vec2 map_size = vec2(2000.0, 2000.0);

void fragment() {
    // 获取当前像素的世界坐标
    vec2 world_pos = FRAGCOORD.xy;
    
    float dist = distance(world_pos, player_world_pos);
    
    if (dist < view_radius) {
        COLOR = texture(TEXTURE, UV);
    } else {
        COLOR = vec4(0.0, 0.0, 0.0, 1.0);
    }
}