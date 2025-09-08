shader_type canvas_item;

//void vertex() {
	// Called for every vertex the material is visible on.
//}

const vec4 startColor = vec4(0.1,0.1,0.1,1);
const float xBound = 0.03;
const float yBound = 0.015;

void fragment() {
	if (UV.x < xBound){
		COLOR = startColor;
		//COLOR.r = -300.0*(xBound-UV.x) +.2;
		//COLOR.b = -300.0*(xBound-UV.x) +.2;
		//COLOR.g = -300.0*(xBound-UV.x) +.2;
	}
	else if (UV.y < yBound){
		COLOR = startColor;
		COLOR.a = 300.0*(yBound-UV.y);
	}
	// Called for every pixel the material is visible on.
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
