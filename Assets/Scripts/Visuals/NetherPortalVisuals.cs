using UnityEngine;

public class NetherPortalVisuals : MonoBehaviour
{
    [Header("Particle Settings")]
    public Color portalColor = new Color(0.8f, 0.2f, 1.0f); 
    public int particleCount = 50;

    void Start()
    {
        SetupPortalMaterial();
        SetupParticles();
    }

    void SetupPortalMaterial()
    {
        Renderer ren = GetComponent<Renderer>();
        if (ren == null) return;

        Shader shader = Shader.Find("Custom/NetherPortal");
        if (shader == null)
        {
            shader = Shader.Find("Standard"); 
        }

        Material mat = new Material(shader);
        ren.material = mat;
    }

    void SetupParticles()
    {
        ParticleSystem ps = GetComponent<ParticleSystem>();
        if (ps == null) ps = gameObject.AddComponent<ParticleSystem>();

        var main = ps.main;
        main.startLifetime = 2.0f;
        main.startSpeed = 0.2f;
        main.startSize = 0.3f;
        main.startColor = portalColor;
        main.simulationSpace = ParticleSystemSimulationSpace.World; 

        var emission = ps.emission;
        emission.rateOverTime = 20;

        var shape = ps.shape;
        shape.shapeType = ParticleSystemShapeType.Box;
        
        var vel = ps.velocityOverLifetime;
        vel.enabled = true;
        vel.x = new ParticleSystem.MinMaxCurve(-0.5f, 0.5f);
        vel.y = new ParticleSystem.MinMaxCurve(0.1f, 1.0f); 
        vel.z = new ParticleSystem.MinMaxCurve(-0.5f, 0.5f);

        var rot = ps.rotationOverLifetime;
        rot.enabled = true;
        rot.z = 45f;

        ParticleSystemRenderer psr = GetComponent<ParticleSystemRenderer>();
        
        Shader smokeShader = Shader.Find("Custom/PortalSmoke");
        if (smokeShader == null) smokeShader = Shader.Find("Particles/Standard Unlit");

        Material particleMat = new Material(smokeShader);
        psr.material = particleMat;
    }
}
