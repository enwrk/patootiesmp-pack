#version 330
#extension GL_ARB_separate_shader_objects : require

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#include <minecraft:fog.glsl>
#include <minecraft:sample_lightmap.glsl>
#endif

#include <minecraft:dynamictransforms.glsl>
#include <minecraft:projection.glsl>

#define PD_HUD_W 144.0
#define PD_MARGIN 2.0
#define PD_TOP 2.0
#define PD_HEAD_SCALE 3.0

layout(location = 0) in vec3 Position;
layout(location = 1) in vec4 Color;
layout(location = 2) in vec2 UV0;
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
layout(location = 3) in ivec2 UV2;
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
uniform sampler2D Sampler2;
layout(location = 0) out float sphericalVertexDistance;
layout(location = 1) out float cylindricalVertexDistance;
#endif

layout(location = 2) out vec4 vertexColor;
layout(location = 3) out vec2 texCoord0;

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    vertexColor = Color * sample_lightmap(Sampler2, UV2);
#else
    vertexColor = Color;
#endif
    texCoord0 = UV0;

#ifdef IS_GUI
    // PatootieDungeons : HUD ancré en haut à gauche (titre de barre de boss centré, largeur PD_HUD_W)
    ivec3 pdTag = ivec3(round(Color.rgb * 255.0));
    if (pdTag.r == 254 && pdTag.g == 254 && (pdTag.b == 251 || pdTag.b == 250)) {
        vec3 pdPos = Position;
        if (pdTag.b == 250) {
            float pdRight = mod(round(UV0.x * 64.0), 16.0) == 0.0 ? 8.0 : 0.0;
            float pdBottom = round(UV0.y * 64.0) >= 16.0 ? 8.0 : 0.0;
            pdPos.xy += vec2(pdRight, pdBottom) * (PD_HEAD_SCALE - 1.0);
        }
        gl_Position = ProjMat * ModelViewMat * vec4(pdPos, 1.0);
        // le client place le titre à floor(largeur / 2) - largeur_titre / 2 (division entière) : on part de là, au pixel près
        float pdGuiW = 2.0 / ProjMat[0][0];
        float pdLeft = floor(pdGuiW * 0.5 + 0.001) - PD_HUD_W * 0.5;
        gl_Position.x += (PD_MARGIN - pdLeft) * ProjMat[0][0] * gl_Position.w;
        gl_Position.y += PD_TOP * ProjMat[1][1] * gl_Position.w;
        vertexColor = vec4(1.0, 1.0, 1.0, Color.a);
    }
#endif
}
