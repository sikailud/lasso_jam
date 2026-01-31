shader_type canvas_item;

uniform float dash_length : hint_range(0.0, 100.0) = 20.0;
uniform float gap_length : hint_range(0.0, 100.0) = 10.0;
uniform float animation_speed : hint_range(0.0, 10.0) = 2.0;
uniform float line_width : hint_range(1.0, 20.0) = 0.3;
uniform vec4 dash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 gap_color : source_color = vec4(0.0, 0.0, 0.0, 0.5);

void fragment() {
    // Get UV coordinates
    vec2 uv = UV;
    
    // Calculate the distance along the perimeter with animation
    float dist = uv.x * 1000.0; // Scale up for better dash visibility
    float animated_dist = dist - TIME * animation_speed * 50.0;
    
    // Create marching ants pattern
    float pattern = mod(animated_dist, dash_length + gap_length);
    
    // Determine if we're in a dash or gap
    float alpha = step(pattern, dash_length);
    
    // Mix between dash and gap colors
    vec4 final_color = mix(gap_color, dash_color, alpha);
    
    COLOR = final_color;
}
