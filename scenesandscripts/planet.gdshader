shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	float x = (UV.x - 0.5) * 2.0;
	float y = (UV.y - 0.5) * 2.0;
	
	float dist = sqrt(x * x + y * y); // what is the exponentiation operator lmao
	
	if (dist < 1.0) {
		COLOR = texture(TEXTURE,UV);
	} else if (dist == 1.0) {
		COLOR = vec4(0,0,0,1);
	} else {
		COLOR = vec4(0,0,0,0);
	}
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
