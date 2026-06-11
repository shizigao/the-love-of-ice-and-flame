shader_type canvas_item;

// 受伤红色强度（0=正常，1=全红，脚本控制这个值）
uniform float hit_intensity : hint_range(0.0, 1.0) = 0.0;
// 自定义红色（可在编辑器调整深浅）
uniform vec4 hit_color : source_color = vec4(1.0, 0.0, 0.0, 0.5);

void fragment() {
    // 1. 获取角色原始纹理颜色
    vec4 original_color = texture(TEXTURE, UV);
    
    // 2. 混合红色：原始颜色 和 红色 按强度插值
    vec3 final_rgb = mix(original_color.rgb, hit_color.rgb, hit_intensity);
    
    // 3. 保留原始透明度，输出最终颜色
    COLOR = vec4(final_rgb, original_color.a);
}