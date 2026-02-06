Shader "Custom/StormSky"
{
    Properties
    {
        _SkyTint ("Sky Tint", Color) = (0.05, 0.05, 0.1, 1)
        _CloudColor ("Cloud Color", Color) = (0.02, 0.02, 0.04, 1)
        _CloudSpeed ("Cloud Speed", Float) = 0.5
        _CloudDensity ("Cloud Density", Float) = 0.5
        _LightningIntensity ("Lightning Intensity", Float) = 0.0
        _LightningPos ("Lightning Position", Vector) = (0, 1, 0, 0)
    }
    SubShader
    {
        Tags { "Queue"="Background" "RenderType"="Background" "PreviewType"="Skybox" }
        Cull Off ZWrite Off

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 texcoord : TEXCOORD0;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float3 texcoord : TEXCOORD0;
                float3 viewDir : TEXCOORD1;
            };

            float4 _SkyTint;
            float4 _CloudColor;
            float _CloudSpeed;
            float _CloudDensity;
            float _LightningIntensity;
            float4 _LightningPos;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.texcoord = v.texcoord;
                o.viewDir = normalize(v.texcoord);
                return o;
            }

            float hash(float3 p) {
                p = frac(p * 0.3183099 + .1);
                p *= 17.0;
                return frac(p.x * p.y * p.z * (p.x + p.y + p.z));
            }

            float noise(float3 x) {
                float3 i = floor(x);
                float3 f = frac(x);
                f = f * f * (3.0 - 2.0 * f);
                return lerp(lerp(lerp(hash(i + float3(0,0,0)), hash(i + float3(1,0,0)), f.x),
                                 lerp(hash(i + float3(0,1,0)), hash(i + float3(1,1,0)), f.x), f.y),
                            lerp(lerp(hash(i + float3(0,0,1)), hash(i + float3(1,0,1)), f.x),
                                 lerp(hash(i + float3(0,1,1)), hash(i + float3(1,1,1)), f.x), f.y), f.z);
            }

            float fbm(float3 p) {
                float f = 0.0;
                float amp = 0.5;
                for(int i=0; i<4; i++) {
                    f += amp * noise(p);
                    p *= 2.0; p+=_Time.y * 0.1; 
                    amp *= 0.5;
                }
                return f;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float3 dir = normalize(i.texcoord);
                
                float3 skyCol = _SkyTint.rgb;
                
                float3 cloudUV = dir * 2.0; 
                cloudUV.y += _Time.y * _CloudSpeed * 0.1;
                cloudUV.x += _Time.y * _CloudSpeed * 0.05;
                
                float clouds = fbm(cloudUV);
                
                float density = smoothstep(0.3, 0.8, clouds + _CloudDensity * 0.2);
                
                float3 finalCol = lerp(skyCol, _CloudColor.rgb, density);
                
                float3 lightningCol = float3(0.8, 0.9, 1.0) * _LightningIntensity;
                
                finalCol += lightningCol * (density * 2.0 + 0.2); 

                return float4(finalCol, 1.0);
            }
            ENDCG
        }
    }
}
