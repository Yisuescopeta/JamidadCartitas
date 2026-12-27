shader_type canvas_item;

uniform bool es_maga = false;
uniform bool es_toxina = false;

uniform vec4 fondo_caballero : source_color =
	vec4(0.50, 0.08, 0.16, 1.0);

uniform vec4 fondo_maga : source_color =
	vec4(0.28, 0.12, 0.47, 1.0);

uniform vec4 energia_caballero : source_color =
	vec4(0.89, 0.14, 0.22, 1.0);

uniform vec4 energia_maga : source_color =
	vec4(0.64, 0.26, 0.91, 1.0);

uniform vec4 fondo_toxina : source_color =
	vec4(0.025, 0.085, 0.045, 1.0);

uniform vec4 energia_toxina : source_color =
	vec4(0.35, 0.90, 0.08, 1.0);

uniform vec4 marco_toxina : source_color =
	vec4(0.12, 0.48, 0.15, 1.0);

void fragment() {
	vec4 color = texture(TEXTURE, UV);

	bool es_fondo = UV.y > 0.45 &&
		distance(color.rgb, vec3(0.616, 0.161, 0.0)) < 0.12;

	bool es_energia = UV.x < 0.36 &&
		UV.y < 0.24 &&
		color.r > color.g * 2.5 &&
		color.r > color.b * 1.5;

	if (es_toxina) {

		float brillo = dot(
			color.rgb,
			vec3(0.299, 0.587, 0.114)
		);

		color.rgb = mix(
			vec3(0.015, 0.035, 0.020),
			marco_toxina.rgb,
			brillo
		);

		if (es_fondo) {
			color.rgb = fondo_toxina.rgb;
		}

		if (es_energia) {
			color.rgb = energia_toxina.rgb;
		}

	} else {

		if (es_fondo) {
			color.rgb = es_maga
				? fondo_maga.rgb
				: fondo_caballero.rgb;
		}

		if (es_energia) {
			vec3 energia = es_maga
				? energia_maga.rgb
				: energia_caballero.rgb;

			color.rgb = energia * (color.r / 0.86);

			if (distance(UV, vec2(0.225, 0.122)) < 0.064) {
				color.rgb = energia;
			}
		}
	}

	COLOR = color;
}