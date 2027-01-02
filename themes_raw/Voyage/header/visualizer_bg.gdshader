shader_type canvas_item;

uniform float rows = 3.5; // how many tiles fit vertically
uniform float scroll_speed = 0.25; // tiles per second

varying vec2 local_pos;

void vertex() {
    local_pos = VERTEX;
}

void fragment() {
    vec2 rect_size = local_pos / UV;
    float rect_aspect = rect_size.x / rect_size.y;
    float image_aspect = TEXTURE_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.x;

    vec2 tiles = vec2(rows * rect_aspect / image_aspect, rows);
    vec2 uv = (UV - 0.5) * tiles + 0.5;
    uv.x += TIME * scroll_speed;
    COLOR = texture(TEXTURE, uv);
}