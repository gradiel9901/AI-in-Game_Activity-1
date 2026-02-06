using UnityEngine;
using System.Collections;

public class StormController : MonoBehaviour
{
    [Header("Atmosphere Settings")]
    public Color stormSkyColor = new Color(0.1f, 0.1f, 0.15f); 
    public Color stormFogColor = new Color(0.05f, 0.05f, 0.1f);
    public float fogDensity = 0.03f;
    
    [Header("Lightning Settings")]
    public float minLightningInterval = 3f;
    public float maxLightningInterval = 10f;
    public Color lightningColor = Color.white;
    public float lightningIntensity = 4.0f;
    
    [Header("Rain Settings")]
    public int maxRainParticles = 2000;

    private Light dirLight;
    private float baseIntensity;
    private Color baseColor;

    private ParticleSystem rainPS;

    private Material skyboxMat;

    void Start()
    {
        dirLight = GetComponent<Light>();
        
        Shader skyShader = Shader.Find("Custom/StormSky");
        if (skyShader != null)
        {
            skyboxMat = new Material(skyShader);
            RenderSettings.skybox = skyboxMat;
        }

        if (dirLight != null)
        {
            baseIntensity = 0.0f; 
            baseColor = stormSkyColor;
            dirLight.intensity = baseIntensity;
            dirLight.color = baseColor;
        }

        SetupFog();
        CreateRainSystem();
        StartCoroutine(LightningRoutine());
    }

    void SetupFog()
    {
        RenderSettings.fog = true;
        RenderSettings.fogMode = FogMode.ExponentialSquared;
        RenderSettings.fogColor = stormFogColor;
        RenderSettings.fogDensity = 0.05f; 
        RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Skybox;
    }

    void CreateRainSystem()
    {
        GameObject rainGO = new GameObject("RainSystem");
        Transform targetParent = Camera.main != null ? Camera.main.transform : transform;
        rainGO.transform.SetParent(targetParent, false);
        rainGO.transform.localPosition = new Vector3(0, 10, 5); 
        rainGO.transform.localRotation = Quaternion.Euler(70, 0, 0); 

        rainPS = rainGO.AddComponent<ParticleSystem>();
        var ren = rainGO.GetComponent<ParticleSystemRenderer>();
        
        Shader rainShader = Shader.Find("Custom/RainDrop");
        if (rainShader == null) rainShader = Shader.Find("Particles/Standard Unlit");
        Material rainMat = new Material(rainShader);
        ren.material = rainMat;
        ren.renderMode = ParticleSystemRenderMode.Billboard; 
        ren.renderMode = ParticleSystemRenderMode.Stretch;
        ren.lengthScale = 5.0f; 
        ren.velocityScale = 0.1f; 

        var main = rainPS.main;
        main.startLifetime = 1.5f;
        main.startSpeed = 20f; 
        main.startSize = 0.1f;
        main.startColor = new Color(1f, 1f, 1f, 0.5f);
        main.maxParticles = maxRainParticles;
        main.simulationSpace = ParticleSystemSimulationSpace.World; 
        main.emitterVelocityMode = ParticleSystemEmitterVelocityMode.Transform;

        var emit = rainPS.emission;
        emit.rateOverTime = 1000; 

        var shape = rainPS.shape;
        shape.shapeType = ParticleSystemShapeType.Box;
        shape.scale = new Vector3(30, 20, 20); 
    }

    IEnumerator LightningRoutine()
    {
        while (true)
        {
            float waitTime = Random.Range(minLightningInterval, maxLightningInterval);
            
            if (skyboxMat != null) skyboxMat.SetFloat("_LightningIntensity", 0);
            
            yield return new WaitForSeconds(waitTime);

            StartCoroutine(FlashSequence());
        }
    }

    IEnumerator FlashSequence()
    {
        float intensity = Random.Range(lightningIntensity * 0.5f, lightningIntensity);
        
        if (skyboxMat != null) skyboxMat.SetFloat("_LightningIntensity", intensity);
        if (dirLight != null) dirLight.intensity = intensity;
        
        yield return new WaitForSeconds(0.1f);
        
        if (skyboxMat != null) skyboxMat.SetFloat("_LightningIntensity", 0);
        if (dirLight != null) dirLight.intensity = baseIntensity;
        
        yield return new WaitForSeconds(0.05f);
        
        if (skyboxMat != null) skyboxMat.SetFloat("_LightningIntensity", intensity * 0.5f);
        if (dirLight != null) dirLight.intensity = intensity * 0.5f;

        float t = 0;
        while(t < 0.5f)
        {
            t += Time.deltaTime;
            float fade = Mathf.Lerp(intensity * 0.5f, 0, t / 0.5f);
            if (skyboxMat != null) skyboxMat.SetFloat("_LightningIntensity", fade);
            if (dirLight != null) dirLight.intensity = fade;
            yield return null;
        }
        
        if (skyboxMat != null) skyboxMat.SetFloat("_LightningIntensity", 0);
        if (dirLight != null) dirLight.intensity = baseIntensity;
    }

    void Update()
    {
    }
}
