Shader "Custom/FireIceAura"
{
    Properties
    {
        _FireColor ("Fire Color", Color) = (1, 0.4, 0, 1) 
        _IceColor ("Ice Color", Color) = (0, 0.8, 1, 1)   
        _BattleSpeed ("Battle Speed", Range(0.1, 5.0)) = 1.5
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

            float4 _FireColor;
            float4 _IceColor;
            float _BattleSpeed;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.normal = UnityObjectToWorldNormal(v.normal);
                o.viewDir = normalize(WorldSpaceViewDir(v.vertex));
                return o;
            }

            float hash(float2 p) { return frac(sin(dot(p, float2(12.9898, 78.233))) * 43758.5453); }
            
            float noise(float2 p) {
                float2 i = floor(p);
                float2 f = frac(p);
                f = f*f*(3.0-2.0*f);
                return lerp(lerp(hash(i + float2(0,0)), hash(i + float2(1,0)), f.x),
                            lerp(hash(i + float2(0,1)), hash(i + float2(1,1)), f.x), f.y);
            }

            float fbm(float2 p) {
                float f = 0.0;
                f += 0.5000 * noise(p); p = p*2.02;
                f += 0.2500 * noise(p); p = p*2.03;
                f += 0.1250 * noise(p); p = p*2.01;
                return f;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float2 fireUV = i.uv * 3.0 + float2(0, -_Time.y * 1.5);
                fireUV += float2(noise(fireUV * 2.0 + _Time.x), 0) * 0.2;
                float firePattern = fbm(fireUV);
                
                float2 iceUV = i.uv * 4.0;
                float icePattern = fbm(iceUV + float2(sin(_Time.y * 0.2), cos(_Time.y * 0.3)));
                icePattern = smoothstep(0.4, 0.6, abs(icePattern - 0.5) * 2.0); 

                float2 battleUV = i.uv * 2.0 + float2(_Time.y * 0.3, _Time.y * 0.1);
                float warper = fbm(battleUV * 0.5);
                float territory = fbm(battleUV + warper);
                
                float dominance = smoothstep(0.4, 0.6, territory); 
                
                float frontier = 1.0 - abs(dominance * 2.0 - 1.0); 
                frontier = pow(frontier, 4.0); 
                
                float3 fireBase = _FireColor.rgb * (0.8 + firePattern * 0.4);
                float3 iceBase = _IceColor.rgb * (0.8 + icePattern * 0.4);
                
                float3 finalColor = lerp(fireBase, iceBase, dominance);
                
                finalColor += float3(1, 1, 1) * frontier * 2.0;

                float fresnel = pow(1.0 - saturate(dot(i.normal, i.viewDir)), 2.5);
                float3 rimColor = lerp(_FireColor.rgb, _IceColor.rgb, dominance);
                finalColor += rimColor * fresnel * 3.0; 

                return float4(finalColor, 1.0);
            }
            ENDCG
        }
    }
}
