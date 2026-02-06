Shader "Custom/FrostShield"
{
    Properties
    {
        _MainColor ("Main Color", Color) = (0.0, 0.4, 1.0, 0.2)
        _RimColor ("Rim Color", Color) = (0.5, 0.8, 1.0, 1)
        _RimPower ("Rim Power", Range(0.1, 10.0)) = 3.0
        
        _LightningColor ("Lightning Color", Color) = (0.8, 0.9, 1.0, 1)
        _LightningScale ("Lightning Scale", Range(1, 50)) = 15.0
        _LightningSpeed ("Lightning Speed", Range(0, 20)) = 10.0
        _LightningWidth ("Lightning Width", Range(0.01, 0.5)) = 0.05
        
        _NoiseScale ("Crystal Scale", Range(1, 100)) = 20.0
        _NoiseSpeed ("Flow Speed", Range(0, 5)) = 0.5
        
        _IntersectionPower ("Intersection Power", Range(0.1, 10)) = 2.0
        _IntersectionColor ("Intersection Color", Color) = (1, 1, 1, 1)
    }
    SubShader
    {
        Tags { 
            "RenderType"="Transparent" 
            "Queue"="Transparent" 
            "IgnoreProjector"="True" 
        }
        LOD 200
        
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
                float4 screenPos : TEXCOORD0; 
                float3 normal : TEXCOORD1;
                float3 viewDir : TEXCOORD2;
                float3 worldPos : TEXCOORD3;
            };

            float4 _MainColor;
            float4 _RimColor;
            float _RimPower;
            
            float4 _LightningColor;
            float _LightningScale;
            float _LightningSpeed;
            float _LightningWidth;

            float _NoiseScale;
            float _NoiseSpeed;
            float _IntersectionPower;
            float4 _IntersectionColor;
            
            sampler2D _CameraDepthTexture;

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
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.screenPos = ComputeScreenPos(o.vertex);
                o.normal = UnityObjectToWorldNormal(v.normal);
                o.worldPos = mul(unity_ObjectToWorld, v.vertex).xyz;
                o.viewDir = WorldSpaceViewDir(v.vertex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float3 normal = normalize(i.normal);
                float3 viewDir = normalize(i.viewDir);
                
                float3 noisePos = i.worldPos * _NoiseScale + float3(0, _Time.y * _NoiseSpeed, 0);
                float n1 = noise(noisePos);
                float crystals = abs(n1 - 0.5);
                crystals = pow(1.0 - crystals, 4.0); 

                float3 lightningPos = i.worldPos * _LightningScale + float3(0, _Time.y * _LightningSpeed, 0);
                float jitterTime = floor(_Time.y * 15.0); 
                lightningPos += float3(jitterTime, jitterTime, jitterTime);
                
                float lNoise = noise(lightningPos);
                
                float lightning = 1.0 - abs(lNoise - 0.5) * 2.0;
                
                lightning = smoothstep(1.0 - _LightningWidth, 1.0, lightning);
                
                lightning *= 5.0;

                float NdotV = saturate(dot(normal, viewDir));
                float rim = pow(1.0 - NdotV, _RimPower);
                
                float sceneZ = LinearEyeDepth(tex2Dproj(_CameraDepthTexture, UNITY_PROJ_COORD(i.screenPos)).r);
                float partZ = i.screenPos.w;
                float diff = sceneZ - partZ;
                float intersection = saturate(1.0 - (diff * _IntersectionPower));
                intersection = pow(intersection, 4.0);
                
                float4 col = _MainColor;
                
                col.rgb += crystals * _RimColor.rgb * 0.3;
                
                col.rgb += lightning * _LightningColor.rgb;
                col.a += lightning; 
                
                col.rgb += rim * _RimColor.rgb;
                col.a += rim;

                col.rgb += intersection * _IntersectionColor.rgb * 2.0; 
                col.a += intersection;

                return saturate(col);
            }
            ENDCG
        }
    }
}
