// 星璃 星辉流光 —— 顶点侧
// 重编译:
//   ShaderCompiler.exe -little "stella_aurora" "stella_aurora.vs" "stella_aurora.ps" "stella_aurora.ksh" -oglsl

uniform mat4 MatrixP;
uniform mat4 MatrixV;
uniform mat4 MatrixW;

attribute vec4 POS2D_UV;

varying vec3 PS_TEXCOORD;
varying vec3 PS_POS;

void main()
{
    vec3 position = vec3(POS2D_UV.xy, 0.0);
    float sampler_index = floor(POS2D_UV.z / 2.0);
    vec3 texcoord = vec3(POS2D_UV.z - 2.0 * sampler_index, POS2D_UV.w, sampler_index);

    vec4 world_pos = MatrixW * vec4(position, 1.0);
    gl_Position = MatrixP * MatrixV * world_pos;

    PS_TEXCOORD = texcoord;
    PS_POS = world_pos.xyz;
}
