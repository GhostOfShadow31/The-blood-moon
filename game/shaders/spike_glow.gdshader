shader_type canvas_item;

// --- Couleur glow ---
uniform vec3 spike_color = vec3(0.275, 0.125, 0.125); // #462020
uniform float color_tolerance = 0.27;

// --- Paramètres de glow ---
uniform float glow_strength : hint_range(0.0, 3.0) = 0.15; // intensité du pixel source
uniform float halo_strength : hint_range(0.0, 3.0) = 0.25; // intensité du halo (garder faible)
uniform float pulse_speed = 2.0;
uniform float pulse_min : hint_range(0.0, 1.0) = 0.5;

// 0.0 = le glow ignore le modulate du nœud, 1.0 = il le suit entièrement
uniform float modulate_follow : hint_range(0.0, 1.0) = 0.0;

float is_glow(vec3 c) {
	return step(distance(c, spike_color), color_tolerance);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	// COLOR = texture * modulate du nœud : on le garde comme base
	vec3 base_rgb = COLOR.rgb;
	float alpha = COLOR.a;

	// Luminosité du modulate (estimée à partir de COLOR et de la texture)
	float tex_lum = dot(tex.rgb, vec3(0.333));
	float mod_v = (tex.a > 0.0)
		? clamp(dot(COLOR.rgb, vec3(0.333)) / max(tex_lum, 0.05), 0.0, 1.0)
		: 1.0;
	float follow = mix(1.0, mod_v, modulate_follow);

	// Couleur émise (rouge sang), avant le CanvasModulate
	vec3 emit_color = vec3(1.0, 0.04, 0.06);

	float pulse = mix(pulse_min, 1.0, 0.5 + 0.5 * sin(TIME * pulse_speed));

	// --- Pixel source ---
	float source = is_glow(tex.rgb);

	// --- Halo : 4 voisins, uniquement sur les pixels opaques de la plante ---
	vec2 px = TEXTURE_PIXEL_SIZE;
	float halo = 0.0;
	halo += is_glow(texture(TEXTURE, UV + vec2(px.x, 0.0)).rgb);
	halo += is_glow(texture(TEXTURE, UV - vec2(px.x, 0.0)).rgb);
	halo += is_glow(texture(TEXTURE, UV + vec2(0.0, px.y)).rgb);
	halo += is_glow(texture(TEXTURE, UV - vec2(0.0, px.y)).rgb);
	halo = halo * 0.25 * (1.0 - source) * step(0.01, tex.a);

	float glow = (source * glow_strength + halo * halo_strength) * pulse * follow;

	COLOR = vec4(base_rgb + emit_color * glow, alpha);
}