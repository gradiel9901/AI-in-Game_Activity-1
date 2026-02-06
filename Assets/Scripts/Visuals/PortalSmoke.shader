Shader "Custom/PortalSmoke"
{
    Properties
    {
        _MainColor ("Color", Color) = (1,1,1,1)
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" "Queue"="Transparent" "IgnoreProjector"="True" }
        LOD 100
        
        Blend SrcAlpha OneMinusSrcAlpha 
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

            fixed4 frag (v2f i) : SV_Target
            {
                float2 uv = i.uv - 0.5;
                float dist = length(uv);
                
                float angle = atan2(uv.y, uv.x);
                
                float spiral = sin(angle * 3.0 + dist * 10.0 - _Time.y * 5.0);
                
                float glow = smoothstep(0.5, 0.0, dist);
                
                glow *= smoothstep(0.5, 0.4, dist);

                glow += spiral * 0.2 * (1.0 - dist * 2.0); 

                float4 col = i.color * _MainColor;
                col.a *= saturate(glow);
                
                return col;
            }
            ENDCG
        }
    }
}
