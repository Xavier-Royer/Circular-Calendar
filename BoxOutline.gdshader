shader_type canvas_item;


//const vec4 outlineColor = vec4(0.6,0.6,0.6,1);
const vec4 outlineColor = vec4(0.2,0.2,0.2,1);

void fragment() {
	// Called for every pixel the material is visible on.
	if (UV.x<0.01){
		COLOR = outlineColor;
	}
	
	if (UV.x>0.99){
		COLOR = outlineColor;
	}
	
	if (UV.y>0.95){
		COLOR = outlineColor;
	}
	
	if (UV.y<0.05){
		COLOR = outlineColor;
	}
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
