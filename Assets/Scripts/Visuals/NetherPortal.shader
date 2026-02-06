Shader "Custom/NetherPortal"
{
    Properties
    {
        _Color1 ("Outer Color", Color) = (0.3, 0.0, 0.5, 1) 
        _Color2 ("Inner Color", Color) = (0.8, 0.2, 1.0, 1) 
        _SwirlSpeed ("Swirl Speed", Range(0.1, 5.0)) = 1.0
        _Distortion ("Distortion Amt", Range(0.0, 1.0)) = 0.5
        _Scale ("Noise Scale", Range(1.0, 20.0)) = 8.0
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
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            float4 _Color1;
            float4 _Color2;
            float _SwirlSpeed;
            float _Distortion;
            float _Scale;

            float random (float2 st) {
                return frac(sin(dot(st.xy, float2(12.9898,78.233))) * 43758.5453123);
            }

            float noise (float2 st) {
                float2 i = floor(st);
                float2 f = frac(st);

                float a = random(i);
                float b = random(i + float2(1.0, 0.0));
                float c = random(i + float2(0.0, 1.0));
                float d = random(i + float2(1.0, 1.0));

                float2 u = f*f*(3.0-2.0*f);

                return lerp(a, b, u.x) + 
                        (c - a)* u.y * (1.0 - u.x) + 
                        (d - b) * u.x * u.y;
            }

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv * _Scale;
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float2 uv = i.uv;
                
                float time = _Time.y * _SwirlSpeed;

                uv.x += sin(uv.y * 2.0 + time) * _Distortion;
                uv.y += cos(uv.x * 2.0 + time * 0.5) * _Distortion;

                float n = noise(uv + float2(0, time));
                
                float n2 = noise(uv * 2.0 - float2(time, 0));
                
                float finalNoise = (n + n2) * 0.5;
                
                float bands = sin(finalNoise * 10.0 + time);
                
                float4 col = lerp(_Color1, _Color2, finalNoise + bands * 0.2);

                return col;
            }
            ENDCG
        }
    }
}
