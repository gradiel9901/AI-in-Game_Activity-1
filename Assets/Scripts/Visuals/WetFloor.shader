Shader "Custom/WetFloor"
{
    Properties
    {
        _MainColor ("Ground Color", Color) = (0.25, 0.15, 0.1, 1) 
        _RippleDensity ("Ripple Density", Float) = 5.0
        _RippleSpeed ("Ripple Speed", Float) = 2.0
        _Wetness ("Wetness Level", Range(0,1)) = 0.9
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
            float _RippleDensity;
            float _RippleSpeed;
            float _Wetness;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv * _RippleDensity; 
                o.normal = UnityObjectToWorldNormal(v.normal);
                o.viewDir = normalize(WorldSpaceViewDir(v.vertex));
                return o;
            }

            float hash(float2 p) { return frac(sin(dot(p, float2(127.1, 311.7))) * 43758.5453); }

            float noise(float2 p) {
                float2 i = floor(p);
                float2 f = frac(p);
                f = f*f*(3.0-2.0*f);
                return lerp(lerp(hash(i), hash(i + float2(1,0)), f.x),
                            lerp(hash(i + float2(0,1)), hash(i + float2(1,1)), f.x), f.y);
            }
            
            float fbm(float2 p) {
                float f = 0.0;
                f += 0.5000 * noise(p); p = p*2.02;
                f += 0.2500 * noise(p); p = p*2.03;
                f += 0.1250 * noise(p); p = p*2.01;
                return f;
            }

            float ripple(float2 uv, float t)
            {
                float2 uv0 = floor(uv);
                float2 uv1 = frac(uv) - 0.5;
                
                float rnd = hash(uv0);
                
                float localTime = t + rnd * 10.0;
                
                float expansion = frac(localTime);
                
                float d = length(uv1);
                
                float ring = smoothstep(0.05, 0.0, abs(d - expansion * 0.5));
                
                float fade = 1.0 - expansion;
                
                return ring * fade;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float soilNoise = fbm(i.uv * 3.0);
                
                float3 baseCol = _MainColor.rgb;
                baseCol *= (0.5 + soilNoise * 0.8);
                
                float r1 = ripple(i.uv, _Time.y * _RippleSpeed);
                float r2 = ripple(i.uv + 0.5, _Time.y * _RippleSpeed + 0.5);
                
                float ripples = saturate(r1 + r2);
                
                baseCol += ripples * 0.05;
                
                float3 lightDir = normalize(float3(0.5, 1, -0.5)); 
                float3 halfVec = normalize(lightDir + i.viewDir);
                
                float3 normalPerturb = float3(fbm(i.uv*10.0) * 0.1, 0, fbm(i.uv*10.0+0.5) * 0.1); 
                normalPerturb += float3(ripples*0.1, 0, ripples*0.1); 
                
                float NdotH = saturate(dot(normalize(i.normal + normalPerturb), halfVec));
                
                float spec = pow(NdotH, 80.0) * _Wetness;
                
                float3 finalCol = baseCol + spec;
                
                float fresnel = pow(1.0 - saturate(dot(i.normal, i.viewDir)), 5.0);
                finalCol += fresnel * 0.15 * _Wetness; 

                return float4(finalCol, 1.0);
            }
            ENDCG
        }
    }
}
