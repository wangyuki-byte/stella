// 星璃 传送门穿越 —— 顶点侧
// 这是 UI effect 着色器, 接口必须跟原版 shaders/ui.ksh 一模一样, 一个字都别改。
// 重编译: ShaderCompiler.exe -little "stella_portal_travel" "stella_portal_travel.vs" "stella_portal_travel.ps" "stella_portal_travel.ksh" -oglsl

uniform mat4 MatrixPVW;

attribute vec3 POSITION;
attribute vec2 TEXCOORD0;
attribute vec4 DIFFUSE;

varying vec2 PS_TEXCOORD;
varying vec4 PS_COLOUR;

void main()
{
	gl_Position = MatrixPVW * vec4( POSITION.xyz, 1.0 );
	PS_TEXCOORD.xy = TEXCOORD0.xy;
	PS_COLOUR.rgba = vec4( DIFFUSE.rgb * DIFFUSE.a, DIFFUSE.a ); // premultiply the alpha
}
