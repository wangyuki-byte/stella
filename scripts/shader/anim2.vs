attribute vec3 POSITION;
attribute vec2 TEXCOORD0;

varying vec3 PS_POS;
varying vec3 PS_TEXCOORD;

void main()
{
	gl_Position = vec4(POSITION.xyz, 1.0);
	PS_TEXCOORD.xy = TEXCOORD0.xy;
} 