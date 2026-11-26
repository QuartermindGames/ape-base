// Copyright © 2020-2026 Quartermind Games, Mark E. Sowden <markelswo@gmail.com>
// Purpose: Base lighting fragment shader.
// Author:  Mark E. Sowden

#include "shared.inc.glsl"
#include "lighting.inc.glsl"
#include "fog.inc.glsl"

#ifdef BLEND_3WAY
#    include "blend_3way.inc.glsl"
#endif

#define DETAIL
#define FOG

vec3 get_lightmap_sample(sampler2D source, vec2 uv)
{
    ivec2 size = textureSize(source, 0);
    vec2 texelSize = vec2(1.0 / size.x, 1.0 / size.y);
    vec2 texelCoord = uv / texelSize - 0.5;
    vec2 texelFloor = floor(texelCoord);
    vec2 texelFrac = texelCoord - texelFloor;

    vec4 o = texture(lightMap, uv);
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv - texelFrac) : o;
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv + vec2(0, -texelFrac.y)) : o;
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv + vec2(texelFrac.x, -texelFrac.y)) : o;
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv + vec2(-texelFrac.x, 0)) : o;
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv + vec2(texelFrac.x, 0)) : o;
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv + vec2(-texelFrac.x, texelFrac.y)) : o;
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv + vec2(0, texelFrac.y)) : o;
    o = (o.r < 0.0 && o.g < 0.0 && o.b < 0.0) ? texture(lightMap, uv + texelFrac) : o;
    return o.rgb;
}

void main()
{
    #ifdef BLEND_3WAY
    vec4 diffuse = blend_samples_3way(u_blendR, u_blendG, u_blendB, vsShared.uv);
    #else
    vec4 diffuse = texture(diffuseMap, vsShared.uv); //psx_tex_fade_mip( diffuseMap, vsShared.uv, vsShared.fadeFactor );
    #endif
    #ifdef ALPHATEST
    if (diffuse.a < 0.1)
    {
        discard;
    }
    #endif

    // diffuse
    vec4 o = diffuse;// * vsShared.colour;

    #ifdef LIGHTMAP
    o.rgb = textureBicubic(lightMap, vsShared.lightmapUV).rgb * o.rgb;
    #endif

    #ifdef DETAIL
    vec3 detail = psx_tex_fade_zero(detailMap, vsShared.uv * 2.0, vsShared.fadeFactor);
    o.rgb = 2.0 * (o.rgb * detail);
    #endif

    #ifdef FOG
    o = fog_apply(o, vsShared.viewPos, vsShared.position);
    #endif

    pl_frag = o;

    /*#else

        vec3 n = normalize( texture( normalMap, vsShared.uv ).rgb * 2.0 - 1.0 );
        n = normalize( vsShared.tbn * n );

        #ifdef LIGHTING
        vec4 lightTerm = lighting_term( n, normalize( vsShared.viewPos - vsShared.position ) );
        #else
        vec4 lightTerm = vec4( 0.0 );
        #endif
        vec4 outp = fog_apply( lightTerm * diffuse, vsShared.viewPos, vsShared.position  );

        pl_frag = outp;

    #endif*/
}
