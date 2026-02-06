Shader "Custom/EnergyGlow"
{
    Properties
    {
        _GlowColor ("Glow Color", Color) = (0, 1, 1, 1) 
        _FresnelPower ("Fresnel Power", Range(0.1, 10)) = 3.0
        _PulseSpeed ("Pulse Speed", Range(0.1, 10)) = 2.0
        _NoiseScale ("Noise Scale", Range(1, 50)) = 20.0
        _DisplacementAmount ("Vertex Wobble", Range(0, 0.5)) = 0.05
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" "Queue"="Transparent" }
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
                float3 normal : NORMAL;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float3 normal : TEXCOORD0;
                float3 viewDir : TEXCOORD1;
                float3 worldPos : TEXCOORD2;
            };

            float4 _GlowColor;
            float _FresnelPower;
            float _PulseSpeed;
            float _NoiseScale;
            float _DisplacementAmount;

            float hash(float n) { return frac(sin(n) * 43758.5453); }

            float noise(float3 x)
            {
                float3 p = floor(x);
                float3 f = frac(x);
                f = f * f * (3.0 - 2.0 * f);
                float n = p.x + p.y * 57.0 + 113.0 * p.z;
                return lerp(lerp(lerp(hash(n + 0.0), hash(n + 1.0), f.x),
                                 lerp(hash(n + 57.0), hash(n + 58.0), f.x), f.y),
                            lerp(lerp(hash(n + 113.0), hash(n + 114.0), f.x),
                                 lerp(hash(n + 170.0), hash(n + 171.0), f.x), f.y), f.z);
            }

            v2f vert (appdata v)
            {
                v2f o;

                float time = _Time.y * _PulseSpeed;
                float3 wobble = v.normal * noise(v.vertex.xyz * 5.0 + time) * _DisplacementAmount;
                
                float4 wobblyVertex = v.vertex + float4(wobble, 0.0);

                o.vertex = UnityObjectToClipPos(wobblyVertex);
                o.normal = UnityObjectToWorldNormal(v.normal);
                o.worldPos = mul(unity_ObjectToWorld, wobblyVertex).xyz;
                o.viewDir = WorldSpaceViewDir(wobblyVertex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float3 normal = normalize(i.normal);
                float3 viewDir = normalize(i.viewDir);

                float NdotV = saturate(dot(normal, viewDir));
                float fresnel = pow(1.0 - NdotV, _FresnelPower);

                float noiseVal = noise(i.worldPos * _NoiseScale * 0.1 + float3(0, _Time.y * _PulseSpeed, 0));
                
                float pulse = 0.8 + 0.2 * sin(_Time.y * _PulseSpeed * 3.0);

                float4 col = _GlowColor;
                col.a = (fresnel + noiseVal * 0.2) * pulse;
                
                col.rgb *= (fresnel * 2.0 + noiseVal) * pulse * 2.0;

                return col;
            }
            ENDCG
        }
    }
}
