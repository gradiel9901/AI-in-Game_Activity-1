Shader "Custom/LightningParticle"
{
    Properties
    {
        _MainColor ("Color", Color) = (1,1,1,1)
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" "Queue"="Transparent" "IgnoreProjector"="True" }
        LOD 100
        
        Blend SrcAlpha One 
        ZWrite Off
        Cull Off

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float4 color : COLOR;
                float2 uv : TEXCOORD0;
            };

            float4 _MainColor;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.color = v.color;
                o.uv = v.uv;
                return o;
            }

            float smoothlyStep(float edge0, float edge1, float x) {
                float t = saturate((x - edge0) / (edge1 - edge0));
                return t * t * (3.0 - 2.0 * t);
            }

            float2 hash2(float2 p) {
                p = float2(dot(p, float2(127.1, 311.7)), dot(p, float2(269.5, 183.3)));
                return -1.0 + 2.0 * frac(sin(p) * 43758.5453123);
            }

            float noise(float2 p) {
                const float K1 = 0.366025404;
                const float K2 = 0.211324865;
                float2 i = floor(p + (p.x + p.y) * K1);
                float2 a = p - i + (i.x + i.y) * K2;
                float2 o = (a.x > a.y) ? float2(1.0, 0.0) : float2(0.0, 1.0);
                float2 b = a - o + K2;
                float2 c = a - 1.0 + 2.0 * K2;
                float3 h = max(0.5 - float3(dot(a, a), dot(b, b), dot(c, c)), 0.0);
                float3 n = h * h * h * h * float3(dot(a, hash2(i + 0.0)), dot(b, hash2(i + o)), dot(c, hash2(i + 1.0)));
                return dot(n, float3(70.0, 70.0, 70.0));
            }
            
            float fbm(float2 uv) {
                float total = 0.0;
                float amplitude = 0.5;
                float2 shift = float2(100.0, 100.0);
                float2x2 rot = float2x2(cos(0.5), sin(0.5), -sin(0.5), cos(0.50));
                
                for (int i = 0; i < 4; ++i) {
                    float val = abs(noise(uv));
                    val = 1.0 - val;
                    val = pow(val, 2.0); 
                    
                    total += val * amplitude;
                    
                    uv = mul(rot, uv * 2.0) + shift;
                    amplitude *= 0.5;
                }
                return total;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float2 uv = i.uv;
                
                float d = abs(uv.x - 0.5);
                float mask = smoothlyStep(0.5, 0.2, d); 
                
                float verticalFade = smoothstep(0.0, 0.1, uv.y) * smoothstep(1.0, 0.8, uv.y);
                mask *= verticalFade;

                float2 noiseUV = uv * float2(3.0, 10.0);
                
                float time = _Time.y * 10.0;
                float seed = floor(time); 
                noiseUV += float2(seed * 1.5, seed * 2.2);

                float lightning = fbm(noiseUV);
                
                lightning = smoothstep(0.6, 0.9, lightning);
                
                float finalBolt = lightning * mask;
                
                finalBolt *= 5.0;

                float4 col = i.color * _MainColor;
                col.rgb *= finalBolt;
                col.a = saturate(finalBolt);

                return col;
            }
            ENDCG
        }
    }
}
