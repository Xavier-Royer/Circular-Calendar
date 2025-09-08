shader_type canvas_item;

//void vertex() {
//	// Called for every vertex the material is visible on.
//}

void fragment() {
	float alpha = sqrt( pow(UV.x-.5,2) + pow(UV.y-.5,2) );
	//COLOR = vec4(0.5,.5,.5,1.0-alpha);
	COLOR = vec4(.5-(alpha/2.0),.5-(alpha/2.0),.5-(alpha/2.0),1.0-alpha);
	
	// Called for every pixel the material is visible on.
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
