Shader "Custom/WetWall"
{
    Properties
    {
        _MainColor ("Brick Color", Color) = (0.5, 0.2, 0.1, 1) 
        _MortarColor ("Mortar Color", Color) = (0.2, 0.2, 0.2, 1) 
        _TrickleSpeed ("Trickle Speed", Float) = 0.5
        _Gloss ("Glossiness", Float) = 0.95
        _BrickScale ("Brick Scale", Float) = 4.0
        _Wetness ("Overall Wetness", Range(0,1)) = 1.0
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : TEXCOORD1;
                float3 viewDir : TEXCOORD3;
            };

            float4 _MainColor;
            float4 _MortarColor;
            float _TrickleSpeed;
            float _Gloss;
            float _BrickScale;
            float _Wetness;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv * _BrickScale;
                o.normal = UnityObjectToWorldNormal(v.normal);
                o.viewDir = normalize(WorldSpaceViewDir(v.vertex));
                return o;
            }

            float hash(float2 p) { return frac(sin(dot(p, float2(12.9898, 78.233))) * 43758.5453); }
            float noise(float2 p) {
                float2 i = floor(p);
                float2 f = frac(p);
                f = f*f*(3.0-2.0*f);
                return lerp(lerp(hash(i), hash(i + float2(1,0)), f.x),
                            lerp(hash(i + float2(0,1)), hash(i + float2(1,1)), f.x), f.y);
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float2 brickUV = i.uv;
                brickUV.x *= 2.0; 
                float row = floor(brickUV.y);
                if (fmod(row, 2.0) > 0.5) brickUV.x += 0.5;
                float2 brickID = floor(brickUV);
                float2 brickPos = frac(brickUV);
                
                float2 edge = smoothstep(0.02, 0.08, brickPos) * smoothstep(0.98, 0.92, brickPos);
                float isBrick = edge.x * edge.y;
                
                float brickVar = hash(brickID);
                float3 brickRGB = _MainColor.rgb * (0.8 + brickVar * 0.4);
                
                float3 baseCol = lerp(_MortarColor.rgb, brickRGB, isBrick);

                baseCol *= lerp(1.0, 0.6, _Wetness);

                float2 trickleUV = i.uv * float2(5.0, 1.0); 
                trickleUV.y += _Time.y * _TrickleSpeed;
                float trickle = noise(trickleUV);
                trickle = smoothstep(0.55, 0.75, trickle);
                
                baseCol *= (1.0 - trickle * 0.2);
                
                float3 lightDir = normalize(float3(0.5, 0.5, -0.5));
                float3 halfVec = normalize(lightDir + i.viewDir);
                
                float3 normal = i.normal;
                
                float NdotH = saturate(dot(normal, halfVec));
                float fresnel = pow(1.0 - saturate(dot(i.normal, i.viewDir)), 4.0);
                
                float globalSpec = pow(NdotH, 40.0) * _Wetness * 0.5;
                
                float trickleSpec = pow(NdotH, 120.0) * trickle * _Gloss * 2.0;
                
                float reflection = fresnel * _Wetness * 0.3;
                reflection += fresnel * trickle * 0.5;
                
                float3 finalCol = baseCol + globalSpec + trickleSpec + reflection;

                return float4(finalCol, 1.0);
            }
            ENDCG
        }
    }
}
