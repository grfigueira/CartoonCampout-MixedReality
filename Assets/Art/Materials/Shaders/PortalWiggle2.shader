Shader "Shader Graphs/PortalWiggleShader"
{
    Properties
    {
        _speed("speed", Float) = 0.4
        [IntRange] _StencilID ("Stencil ID", Range(0, 255)) = 0
        [HideInInspector]_QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector]_QueueControl("_QueueControl", Float) = -1
        [HideInInspector][NoScaleOffset]unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset]unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}
    }
    SubShader
    {
        Tags
        {
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque"
            "UniversalMaterialType" = "Lit"
            "Queue"="Geometry"
            "DisableBatching"="False"
            "ShaderGraphShader"="true"
            "ShaderGraphTargetId"="UniversalLitSubTarget"
        }
        Pass
        {
            Name "Universal Forward"
            Tags
            {
                "LightMode" = "UniversalForward"
            }
        
        // Render State
        Cull Back
        Blend Zero One
        ZTest LEqual
        ZWrite Off
        AlphaToMask On
        
        Stencil
        {
            Ref[_StencilID]
            Comp Always
            Pass Replace
        }

        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma multi_compile_instancing
        #pragma multi_compile_fog
        #pragma instancing_options renderinglayer
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        #pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
        #pragma multi_compile _ LIGHTMAP_ON
        #pragma multi_compile _ DYNAMICLIGHTMAP_ON
        #pragma multi_compile _ DIRLIGHTMAP_COMBINED
        #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
        #pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
        #pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
        #pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
        #pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
        #pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
        #pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
        #pragma multi_compile _ SHADOWS_SHADOWMASK
        #pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
        #pragma multi_compile_fragment _ _LIGHT_LAYERS
        #pragma multi_compile_fragment _ DEBUG_DISPLAY
        #pragma multi_compile_fragment _ _LIGHT_COOKIES
        #pragma multi_compile _ _FORWARD_PLUS
        #pragma multi_compile _ EVALUATE_SH_MIXED EVALUATE_SH_VERTEX
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define ATTRIBUTES_NEED_TEXCOORD1
        #define ATTRIBUTES_NEED_TEXCOORD2
        #define VARYINGS_NEED_POSITION_WS
        #define VARYINGS_NEED_NORMAL_WS
        #define VARYINGS_NEED_TANGENT_WS
        #define VARYINGS_NEED_TEXCOORD0
        #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
        #define VARYINGS_NEED_SHADOW_COORD
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_FORWARD
        #define _FOG_FRAGMENT 1
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
             float4 uv1 : TEXCOORD1;
             float4 uv2 : TEXCOORD2;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float3 positionWS;
             float3 normalWS;
             float4 tangentWS;
             float4 texCoord0;
            #if defined(LIGHTMAP_ON)
             float2 staticLightmapUV;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
             float2 dynamicLightmapUV;
            #endif
            #if !defined(LIGHTMAP_ON)
             float3 sh;
            #endif
             float4 fogFactorAndVertexLight;
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
             float4 shadowCoord;
            #endif
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float3 TangentSpaceNormal;
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
            #if defined(LIGHTMAP_ON)
             float2 staticLightmapUV : INTERP0;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
             float2 dynamicLightmapUV : INTERP1;
            #endif
            #if !defined(LIGHTMAP_ON)
             float3 sh : INTERP2;
            #endif
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
             float4 shadowCoord : INTERP3;
            #endif
             float4 tangentWS : INTERP4;
             float4 texCoord0 : INTERP5;
             float4 fogFactorAndVertexLight : INTERP6;
             float3 positionWS : INTERP7;
             float3 normalWS : INTERP8;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            #if defined(LIGHTMAP_ON)
            output.staticLightmapUV = input.staticLightmapUV;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
            output.dynamicLightmapUV = input.dynamicLightmapUV;
            #endif
            #if !defined(LIGHTMAP_ON)
            output.sh = input.sh;
            #endif
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
            output.shadowCoord = input.shadowCoord;
            #endif
            output.tangentWS.xyzw = input.tangentWS;
            output.texCoord0.xyzw = input.texCoord0;
            output.fogFactorAndVertexLight.xyzw = input.fogFactorAndVertexLight;
            output.positionWS.xyz = input.positionWS;
            output.normalWS.xyz = input.normalWS;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            #if defined(LIGHTMAP_ON)
            output.staticLightmapUV = input.staticLightmapUV;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
            output.dynamicLightmapUV = input.dynamicLightmapUV;
            #endif
            #if !defined(LIGHTMAP_ON)
            output.sh = input.sh;
            #endif
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
            output.shadowCoord = input.shadowCoord;
            #endif
            output.tangentWS = input.tangentWS.xyzw;
            output.texCoord0 = input.texCoord0.xyzw;
            output.fogFactorAndVertexLight = input.fogFactorAndVertexLight.xyzw;
            output.positionWS = input.positionWS.xyz;
            output.normalWS = input.normalWS.xyz;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float3 BaseColor;
            float3 NormalTS;
            float3 Emission;
            float Metallic;
            float Smoothness;
            float Occlusion;
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.BaseColor = IsGammaSpace() ? float3(0.1792453, 0.1792453, 0.1792453) : SRGBToLinear(float3(0.1792453, 0.1792453, 0.1792453));
            surface.NormalTS = IN.TangentSpaceNormal;
            surface.Emission = float3(0, 0, 0);
            surface.Metallic = float(0);
            surface.Smoothness = float(0.5);
            surface.Occlusion = float(1);
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
            output.TangentSpaceNormal = float3(0.0f, 0.0f, 1.0f);
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/PBRForwardPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "GBuffer"
            Tags
            {
                "LightMode" = "UniversalGBuffer"
            }
        
        // Render State
        Cull Back
        Blend One Zero
        ZTest LEqual
        ZWrite On
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 4.5
        #pragma exclude_renderers gles gles3 glcore
        #pragma multi_compile_instancing
        #pragma multi_compile_fog
        #pragma instancing_options renderinglayer
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        #pragma multi_compile _ LIGHTMAP_ON
        #pragma multi_compile _ DYNAMICLIGHTMAP_ON
        #pragma multi_compile _ DIRLIGHTMAP_COMBINED
        #pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
        #pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
        #pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
        #pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
        #pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
        #pragma multi_compile _ SHADOWS_SHADOWMASK
        #pragma multi_compile _ _MIXED_LIGHTING_SUBTRACTIVE
        #pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
        #pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT
        #pragma multi_compile_fragment _ _RENDER_PASS_ENABLED
        #pragma multi_compile_fragment _ DEBUG_DISPLAY
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define ATTRIBUTES_NEED_TEXCOORD1
        #define ATTRIBUTES_NEED_TEXCOORD2
        #define VARYINGS_NEED_POSITION_WS
        #define VARYINGS_NEED_NORMAL_WS
        #define VARYINGS_NEED_TANGENT_WS
        #define VARYINGS_NEED_TEXCOORD0
        #define VARYINGS_NEED_FOG_AND_VERTEX_LIGHT
        #define VARYINGS_NEED_SHADOW_COORD
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_GBUFFER
        #define _FOG_FRAGMENT 1
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
             float4 uv1 : TEXCOORD1;
             float4 uv2 : TEXCOORD2;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float3 positionWS;
             float3 normalWS;
             float4 tangentWS;
             float4 texCoord0;
            #if defined(LIGHTMAP_ON)
             float2 staticLightmapUV;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
             float2 dynamicLightmapUV;
            #endif
            #if !defined(LIGHTMAP_ON)
             float3 sh;
            #endif
             float4 fogFactorAndVertexLight;
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
             float4 shadowCoord;
            #endif
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float3 TangentSpaceNormal;
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
            #if defined(LIGHTMAP_ON)
             float2 staticLightmapUV : INTERP0;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
             float2 dynamicLightmapUV : INTERP1;
            #endif
            #if !defined(LIGHTMAP_ON)
             float3 sh : INTERP2;
            #endif
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
             float4 shadowCoord : INTERP3;
            #endif
             float4 tangentWS : INTERP4;
             float4 texCoord0 : INTERP5;
             float4 fogFactorAndVertexLight : INTERP6;
             float3 positionWS : INTERP7;
             float3 normalWS : INTERP8;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            #if defined(LIGHTMAP_ON)
            output.staticLightmapUV = input.staticLightmapUV;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
            output.dynamicLightmapUV = input.dynamicLightmapUV;
            #endif
            #if !defined(LIGHTMAP_ON)
            output.sh = input.sh;
            #endif
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
            output.shadowCoord = input.shadowCoord;
            #endif
            output.tangentWS.xyzw = input.tangentWS;
            output.texCoord0.xyzw = input.texCoord0;
            output.fogFactorAndVertexLight.xyzw = input.fogFactorAndVertexLight;
            output.positionWS.xyz = input.positionWS;
            output.normalWS.xyz = input.normalWS;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            #if defined(LIGHTMAP_ON)
            output.staticLightmapUV = input.staticLightmapUV;
            #endif
            #if defined(DYNAMICLIGHTMAP_ON)
            output.dynamicLightmapUV = input.dynamicLightmapUV;
            #endif
            #if !defined(LIGHTMAP_ON)
            output.sh = input.sh;
            #endif
            #if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
            output.shadowCoord = input.shadowCoord;
            #endif
            output.tangentWS = input.tangentWS.xyzw;
            output.texCoord0 = input.texCoord0.xyzw;
            output.fogFactorAndVertexLight = input.fogFactorAndVertexLight.xyzw;
            output.positionWS = input.positionWS.xyz;
            output.normalWS = input.normalWS.xyz;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float3 BaseColor;
            float3 NormalTS;
            float3 Emission;
            float Metallic;
            float Smoothness;
            float Occlusion;
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.BaseColor = IsGammaSpace() ? float3(0.1792453, 0.1792453, 0.1792453) : SRGBToLinear(float3(0.1792453, 0.1792453, 0.1792453));
            surface.NormalTS = IN.TangentSpaceNormal;
            surface.Emission = float3(0, 0, 0);
            surface.Metallic = float(0);
            surface.Smoothness = float(0.5);
            surface.Occlusion = float(1);
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
            output.TangentSpaceNormal = float3(0.0f, 0.0f, 1.0f);
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/UnityGBuffer.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/PBRGBufferPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "ShadowCaster"
            Tags
            {
                "LightMode" = "ShadowCaster"
            }
        
        // Render State
        Cull Back
        ZTest LEqual
        ZWrite On
        ColorMask 0
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma multi_compile_instancing
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        #pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define VARYINGS_NEED_NORMAL_WS
        #define VARYINGS_NEED_TEXCOORD0
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_SHADOWCASTER
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float3 normalWS;
             float4 texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0 : INTERP0;
             float3 normalWS : INTERP1;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            output.texCoord0.xyzw = input.texCoord0;
            output.normalWS.xyz = input.normalWS;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            output.texCoord0 = input.texCoord0.xyzw;
            output.normalWS = input.normalWS.xyz;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShadowCasterPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "DepthOnly"
            Tags
            {
                "LightMode" = "DepthOnly"
            }
        
        // Render State
        Cull Back
        ZTest LEqual
        ZWrite On
        ColorMask R
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma multi_compile_instancing
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        // PassKeywords: <None>
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define VARYINGS_NEED_TEXCOORD0
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_DEPTHONLY
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0 : INTERP0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            output.texCoord0.xyzw = input.texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            output.texCoord0 = input.texCoord0.xyzw;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/DepthOnlyPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "DepthNormals"
            Tags
            {
                "LightMode" = "DepthNormals"
            }
        
        // Render State
        Cull Back
        ZTest LEqual
        ZWrite On
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma multi_compile_instancing
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        // PassKeywords: <None>
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define ATTRIBUTES_NEED_TEXCOORD1
        #define VARYINGS_NEED_NORMAL_WS
        #define VARYINGS_NEED_TANGENT_WS
        #define VARYINGS_NEED_TEXCOORD0
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_DEPTHNORMALS
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
             float4 uv1 : TEXCOORD1;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float3 normalWS;
             float4 tangentWS;
             float4 texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float3 TangentSpaceNormal;
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
             float4 tangentWS : INTERP0;
             float4 texCoord0 : INTERP1;
             float3 normalWS : INTERP2;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            output.tangentWS.xyzw = input.tangentWS;
            output.texCoord0.xyzw = input.texCoord0;
            output.normalWS.xyz = input.normalWS;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            output.tangentWS = input.tangentWS.xyzw;
            output.texCoord0 = input.texCoord0.xyzw;
            output.normalWS = input.normalWS.xyz;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float3 NormalTS;
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.NormalTS = IN.TangentSpaceNormal;
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
            output.TangentSpaceNormal = float3(0.0f, 0.0f, 1.0f);
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/DepthNormalsOnlyPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "Meta"
            Tags
            {
                "LightMode" = "Meta"
            }
        
        // Render State
        Cull Off
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        #pragma shader_feature _ EDITOR_VISUALIZATION
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define ATTRIBUTES_NEED_TEXCOORD1
        #define ATTRIBUTES_NEED_TEXCOORD2
        #define VARYINGS_NEED_TEXCOORD0
        #define VARYINGS_NEED_TEXCOORD1
        #define VARYINGS_NEED_TEXCOORD2
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_META
        #define _FOG_FRAGMENT 1
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/MetaInput.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
             float4 uv1 : TEXCOORD1;
             float4 uv2 : TEXCOORD2;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0;
             float4 texCoord1;
             float4 texCoord2;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0 : INTERP0;
             float4 texCoord1 : INTERP1;
             float4 texCoord2 : INTERP2;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            output.texCoord0.xyzw = input.texCoord0;
            output.texCoord1.xyzw = input.texCoord1;
            output.texCoord2.xyzw = input.texCoord2;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            output.texCoord0 = input.texCoord0.xyzw;
            output.texCoord1 = input.texCoord1.xyzw;
            output.texCoord2 = input.texCoord2.xyzw;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float3 BaseColor;
            float3 Emission;
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.BaseColor = IsGammaSpace() ? float3(0.1792453, 0.1792453, 0.1792453) : SRGBToLinear(float3(0.1792453, 0.1792453, 0.1792453));
            surface.Emission = float3(0, 0, 0);
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/LightingMetaPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "SceneSelectionPass"
            Tags
            {
                "LightMode" = "SceneSelectionPass"
            }
        
        // Render State
        Cull Off
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        // PassKeywords: <None>
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define VARYINGS_NEED_TEXCOORD0
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_DEPTHONLY
        #define SCENESELECTIONPASS 1
        #define ALPHA_CLIP_THRESHOLD 1
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0 : INTERP0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            output.texCoord0.xyzw = input.texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            output.texCoord0 = input.texCoord0.xyzw;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/SelectionPickingPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "ScenePickingPass"
            Tags
            {
                "LightMode" = "Picking"
            }
        
        // Render State
        Cull Back
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        // PassKeywords: <None>
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define VARYINGS_NEED_TEXCOORD0
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_DEPTHONLY
        #define SCENEPICKINGPASS 1
        #define ALPHA_CLIP_THRESHOLD 1
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0 : INTERP0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            output.texCoord0.xyzw = input.texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            output.texCoord0 = input.texCoord0.xyzw;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/SelectionPickingPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
        Pass
        {
            Name "Universal 2D"
            Tags
            {
                "LightMode" = "Universal2D"
            }
        
        // Render State
        Cull Back
        Blend One Zero
        ZTest LEqual
        ZWrite On
        
        // Debug
        // <None>
        
        // --------------------------------------------------
        // Pass
        
        HLSLPROGRAM
        
        // Pragmas
        #pragma target 2.0
        #pragma vertex vert
        #pragma fragment frag
        
        // Keywords
        // PassKeywords: <None>
        // GraphKeywords: <None>
        
        // Defines
        
        #define _NORMALMAP 1
        #define _NORMAL_DROPOFF_TS 1
        #define ATTRIBUTES_NEED_NORMAL
        #define ATTRIBUTES_NEED_TANGENT
        #define ATTRIBUTES_NEED_TEXCOORD0
        #define VARYINGS_NEED_TEXCOORD0
        #define FEATURES_GRAPH_VERTEX
        /* WARNING: $splice Could not find named fragment 'PassInstancing' */
        #define SHADERPASS SHADERPASS_2D
        #define _ALPHATEST_ON 1
        
        
        // custom interpolator pre-include
        /* WARNING: $splice Could not find named fragment 'sgci_CustomInterpolatorPreInclude' */
        
        // Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
        #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"
        
        // --------------------------------------------------
        // Structs and Packing
        
        // custom interpolators pre packing
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPrePacking' */
        
        struct Attributes
        {
             float3 positionOS : POSITION;
             float3 normalOS : NORMAL;
             float4 tangentOS : TANGENT;
             float4 uv0 : TEXCOORD0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : INSTANCEID_SEMANTIC;
            #endif
        };
        struct Varyings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        struct SurfaceDescriptionInputs
        {
             float4 uv0;
             float3 TimeParameters;
        };
        struct VertexDescriptionInputs
        {
             float3 ObjectSpaceNormal;
             float3 ObjectSpaceTangent;
             float3 ObjectSpacePosition;
        };
        struct PackedVaryings
        {
             float4 positionCS : SV_POSITION;
             float4 texCoord0 : INTERP0;
            #if UNITY_ANY_INSTANCING_ENABLED
             uint instanceID : CUSTOM_INSTANCE_ID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
             uint stereoTargetEyeIndexAsBlendIdx0 : BLENDINDICES0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
             uint stereoTargetEyeIndexAsRTArrayIdx : SV_RenderTargetArrayIndex;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
             FRONT_FACE_TYPE cullFace : FRONT_FACE_SEMANTIC;
            #endif
        };
        
        PackedVaryings PackVaryings (Varyings input)
        {
            PackedVaryings output;
            ZERO_INITIALIZE(PackedVaryings, output);
            output.positionCS = input.positionCS;
            output.texCoord0.xyzw = input.texCoord0;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        Varyings UnpackVaryings (PackedVaryings input)
        {
            Varyings output;
            output.positionCS = input.positionCS;
            output.texCoord0 = input.texCoord0.xyzw;
            #if UNITY_ANY_INSTANCING_ENABLED
            output.instanceID = input.instanceID;
            #endif
            #if (defined(UNITY_STEREO_MULTIVIEW_ENABLED)) || (defined(UNITY_STEREO_INSTANCING_ENABLED) && (defined(SHADER_API_GLES3) || defined(SHADER_API_GLCORE)))
            output.stereoTargetEyeIndexAsBlendIdx0 = input.stereoTargetEyeIndexAsBlendIdx0;
            #endif
            #if (defined(UNITY_STEREO_INSTANCING_ENABLED))
            output.stereoTargetEyeIndexAsRTArrayIdx = input.stereoTargetEyeIndexAsRTArrayIdx;
            #endif
            #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
            output.cullFace = input.cullFace;
            #endif
            return output;
        }
        
        
        // --------------------------------------------------
        // Graph
        
        // Graph Properties
        CBUFFER_START(UnityPerMaterial)
        float _speed;
        CBUFFER_END
        
        
        // Object and Global properties
        
        // Graph Includes
        #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Hashes.hlsl"
        
        // -- Property used by ScenePickingPass
        #ifdef SCENEPICKINGPASS
        float4 _SelectionID;
        #endif
        
        // -- Properties used by SceneSelectionPass
        #ifdef SCENESELECTIONPASS
        int _ObjectId;
        int _PassValue;
        #endif
        
        // Graph Functions
        
        void Unity_Subtract_float(float A, float B, out float Out)
        {
            Out = A - B;
        }
        
        void Unity_Multiply_float_float(float A, float B, out float Out)
        {
            Out = A * B;
        }
        
        void Unity_Add_float4(float4 A, float4 B, out float4 Out)
        {
            Out = A + B;
        }
        
        float Unity_SimpleNoise_ValueNoise_Deterministic_float (float2 uv)
        {
            float2 i = floor(uv);
            float2 f = frac(uv);
            f = f * f * (3.0 - 2.0 * f);
            uv = abs(frac(uv) - 0.5);
            float2 c0 = i + float2(0.0, 0.0);
            float2 c1 = i + float2(1.0, 0.0);
            float2 c2 = i + float2(0.0, 1.0);
            float2 c3 = i + float2(1.0, 1.0);
            float r0; Hash_Tchou_2_1_float(c0, r0);
            float r1; Hash_Tchou_2_1_float(c1, r1);
            float r2; Hash_Tchou_2_1_float(c2, r2);
            float r3; Hash_Tchou_2_1_float(c3, r3);
            float bottomOfGrid = lerp(r0, r1, f.x);
            float topOfGrid = lerp(r2, r3, f.x);
            float t = lerp(bottomOfGrid, topOfGrid, f.y);
            return t;
        }
        
        void Unity_SimpleNoise_Deterministic_float(float2 UV, float Scale, out float Out)
        {
            float freq, amp;
            Out = 0.0f;
            freq = pow(2.0, float(0));
            amp = pow(0.5, float(3-0));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(1));
            amp = pow(0.5, float(3-1));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
            freq = pow(2.0, float(2));
            amp = pow(0.5, float(3-2));
            Out += Unity_SimpleNoise_ValueNoise_Deterministic_float(float2(UV.xy*(Scale/freq)))*amp;
        }
        
        void Unity_Smoothstep_float(float Edge1, float Edge2, float In, out float Out)
        {
            Out = smoothstep(Edge1, Edge2, In);
        }
        
        void Unity_Step_float(float Edge, float In, out float Out)
        {
            Out = step(Edge, In);
        }
        
        void Unity_Remap_float(float In, float2 InMinMax, float2 OutMinMax, out float Out)
        {
            Out = OutMinMax.x + (In - InMinMax.x) * (OutMinMax.y - OutMinMax.x) / (InMinMax.y - InMinMax.x);
        }
        
        // Custom interpolators pre vertex
        /* WARNING: $splice Could not find named fragment 'CustomInterpolatorPreVertex' */
        
        // Graph Vertex
        struct VertexDescription
        {
            float3 Position;
            float3 Normal;
            float3 Tangent;
        };
        
        VertexDescription VertexDescriptionFunction(VertexDescriptionInputs IN)
        {
            VertexDescription description = (VertexDescription)0;
            description.Position = IN.ObjectSpacePosition;
            description.Normal = IN.ObjectSpaceNormal;
            description.Tangent = IN.ObjectSpaceTangent;
            return description;
        }
        
        // Custom interpolators, pre surface
        #ifdef FEATURES_GRAPH_VERTEX
        Varyings CustomInterpolatorPassThroughFunc(inout Varyings output, VertexDescription input)
        {
        return output;
        }
        #define CUSTOMINTERPOLATOR_VARYPASSTHROUGH_FUNC
        #endif
        
        // Graph Pixel
        struct SurfaceDescription
        {
            float3 BaseColor;
            float Alpha;
            float AlphaClipThreshold;
        };
        
        SurfaceDescription SurfaceDescriptionFunction(SurfaceDescriptionInputs IN)
        {
            SurfaceDescription surface = (SurfaceDescription)0;
            float4 _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4 = IN.uv0;
            float _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float = _UV_75a7336f67b247f189421732a6744652_Out_0_Vector4.y;
            float _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float);
            float4 _UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4 = IN.uv0;
            float _Property_b24dc58a870d4db79260600e64139457_Out_0_Float = _speed;
            float _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float;
            Unity_Multiply_float_float(IN.TimeParameters.x, _Property_b24dc58a870d4db79260600e64139457_Out_0_Float, _Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float);
            float4 _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4;
            Unity_Add_float4(_UV_9f6145a9e8ef4a9ebca4403affc20dd7_Out_0_Vector4, (_Multiply_e5c37986f86d4655af4414f3ecfce679_Out_2_Float.xxxx), _Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4);
            float _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float;
            Unity_SimpleNoise_Deterministic_float((_Add_ade070e9fea44aa99503dbcd9b97ab25_Out_2_Vector4.xy), float(30.4), _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float);
            float _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_943e98b4e07344ac9cee23c1e7487080_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float);
            float _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.35), _Multiply_490f6dd726ce49e0b7de3d8af3ca6937_Out_2_Float, _Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float);
            float _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float;
            Unity_Step_float(_Smoothstep_c64a729f3a71407c9a7dfe492fd0c41e_Out_3_Float, float(0.31), _Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float);
            float4 _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4 = IN.uv0;
            float _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float = _UV_6440a53a227d4b5882f7d17c629e6591_Out_0_Vector4.x;
            float _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float;
            Unity_Subtract_float(float(1), _Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float);
            float _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float;
            Unity_Multiply_float_float(_Subtract_16d9b569758541fdb2fedffa1f34a78a_Out_2_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float);
            float _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_440213a3c9e54feab77fe6fae7bdc5a5_Out_2_Float, _Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float);
            float _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float;
            Unity_Step_float(_Smoothstep_99f70fb2ba084ae9ac088c314c406a2a_Out_3_Float, float(0.31), _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float);
            float _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float;
            Unity_Multiply_float_float(_Step_3f0a38596c03423a9b33e764170fad6f_Out_2_Float, _Step_200841d517e7423db56ad243ddf0b423_Out_2_Float, _Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float);
            float _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_868c2b750cb84e2a8e424b29f44b1d36_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float);
            float _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.38), _Multiply_7dfea0f07a2a42b499390469ab25bff5_Out_2_Float, _Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float);
            float _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float;
            Unity_Step_float(_Smoothstep_9b5ab8da9246499d8ab467a48d78e86f_Out_3_Float, float(0.31), _Step_d57fca26474a4dcea3addac53792339e_Out_2_Float);
            float _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float;
            Unity_Multiply_float_float(_Swizzle_df17e07521cc4662b5b3fe5cf660525d_Out_1_Float, _SimpleNoise_90e45b3332564df683718475e7d1daef_Out_2_Float, _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float);
            float _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float;
            Unity_Smoothstep_float(float(0.83), float(-1.24), _Multiply_8ec114f8ff6c49788041da82756b8605_Out_2_Float, _Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float);
            float _Step_d21029da666143979663e4344d37fbe5_Out_2_Float;
            Unity_Step_float(_Smoothstep_cf2f584aaf794ca2a11e6fc2374da2e8_Out_3_Float, float(0.34), _Step_d21029da666143979663e4344d37fbe5_Out_2_Float);
            float _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float;
            Unity_Multiply_float_float(_Step_d57fca26474a4dcea3addac53792339e_Out_2_Float, _Step_d21029da666143979663e4344d37fbe5_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float);
            float _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            Unity_Multiply_float_float(_Multiply_bd7f77bea5c0423faa17265fd33b1854_Out_2_Float, _Multiply_9cf59107eff34470b2ea4892c4fb2e6f_Out_2_Float, _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float);
            float _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            Unity_Remap_float(IN.TimeParameters.y, float2 (-1, 1), float2 (0, 1), _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float);
            surface.BaseColor = IsGammaSpace() ? float3(0.1792453, 0.1792453, 0.1792453) : SRGBToLinear(float3(0.1792453, 0.1792453, 0.1792453));
            surface.Alpha = _Multiply_3734d2df4b214aabb7ad9bc48605cf55_Out_2_Float;
            surface.AlphaClipThreshold = _Remap_993d339a8aa24b449b50d10f2bfcb121_Out_3_Float;
            return surface;
        }
        
        // --------------------------------------------------
        // Build Graph Inputs
        #ifdef HAVE_VFX_MODIFICATION
        #define VFX_SRP_ATTRIBUTES Attributes
        #define VFX_SRP_VARYINGS Varyings
        #define VFX_SRP_SURFACE_INPUTS SurfaceDescriptionInputs
        #endif
        VertexDescriptionInputs BuildVertexDescriptionInputs(Attributes input)
        {
            VertexDescriptionInputs output;
            ZERO_INITIALIZE(VertexDescriptionInputs, output);
        
            output.ObjectSpaceNormal =                          input.normalOS;
            output.ObjectSpaceTangent =                         input.tangentOS.xyz;
            output.ObjectSpacePosition =                        input.positionOS;
        
            return output;
        }
        SurfaceDescriptionInputs BuildSurfaceDescriptionInputs(Varyings input)
        {
            SurfaceDescriptionInputs output;
            ZERO_INITIALIZE(SurfaceDescriptionInputs, output);
        
        #ifdef HAVE_VFX_MODIFICATION
        #if VFX_USE_GRAPH_VALUES
            uint instanceActiveIndex = asuint(UNITY_ACCESS_INSTANCED_PROP(PerInstance, _InstanceActiveIndex));
            /* WARNING: $splice Could not find named fragment 'VFXLoadGraphValues' */
        #endif
            /* WARNING: $splice Could not find named fragment 'VFXSetFragInputs' */
        
        #endif
        
            
        
        
        
        
        
        
            #if UNITY_UV_STARTS_AT_TOP
            #else
            #endif
        
        
            output.uv0 = input.texCoord0;
            output.TimeParameters = _TimeParameters.xyz; // This is mainly for LW as HD overwrite this value
        #if defined(SHADER_STAGE_FRAGMENT) && defined(VARYINGS_NEED_CULLFACE)
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN output.FaceSign =                    IS_FRONT_VFACE(input.cullFace, true, false);
        #else
        #define BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        #endif
        #undef BUILD_SURFACE_DESCRIPTION_INPUTS_OUTPUT_FACESIGN
        
                return output;
        }
        
        // --------------------------------------------------
        // Main
        
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/Varyings.hlsl"
        #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/PBR2DPass.hlsl"
        
        // --------------------------------------------------
        // Visual Effect Vertex Invocations
        #ifdef HAVE_VFX_MODIFICATION
        #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/VisualEffectVertex.hlsl"
        #endif
        
        ENDHLSL
        }
    }
    CustomEditor "UnityEditor.ShaderGraph.GenericShaderGraphMaterialGUI"
    CustomEditorForRenderPipeline "UnityEditor.ShaderGraphLitGUI" "UnityEngine.Rendering.Universal.UniversalRenderPipelineAsset"
    FallBack "Hidden/Shader Graph/FallbackError"
}