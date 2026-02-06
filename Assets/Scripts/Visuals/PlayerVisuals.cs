using UnityEngine;

public class PlayerVisuals : MonoBehaviour
{
    void Start()
    {
        ApplyAuraShader();
        CreateDualParticleSystems();
    }

    void ApplyAuraShader()
    {
        Renderer ren = GetComponentInChildren<Renderer>();
        if (ren == null) return;

        Shader s = Shader.Find("Custom/FireIceAura");
        if (s == null) s = Shader.Find("Standard");

        Material mat = new Material(s);
        ren.material = mat;
    }

    void CreateDualParticleSystems()
    {
        Shader orbShader = Shader.Find("Custom/OrbParticle");
        if (orbShader == null) orbShader = Shader.Find("Particles/Standard Unlit");
        Material orbMat = new Material(orbShader);

        GameObject fireGO = new GameObject("FireParticles");
        fireGO.transform.SetParent(transform, false);
        var firePS = fireGO.AddComponent<ParticleSystem>();
        var fireRen = fireGO.GetComponent<ParticleSystemRenderer>();
        fireRen.material = orbMat;
        fireRen.renderMode = ParticleSystemRenderMode.Billboard;
        
        var fMain = firePS.main;
        fMain.startColor = new Color(1f, 0.4f, 0f, 1f); 
        fMain.startSize = new ParticleSystem.MinMaxCurve(0.1f, 0.3f);
        fMain.startLifetime = 1.0f;
        fMain.startSpeed = 2.0f;
        fMain.simulationSpace = ParticleSystemSimulationSpace.World;
        
        var fVol = firePS.shape;
        fVol.shapeType = ParticleSystemShapeType.Sphere;
        fVol.radius = 0.5f;

        var fVel = firePS.velocityOverLifetime;
        fVel.enabled = true;
        fVel.y = new ParticleSystem.MinMaxCurve(1.5f, 3.0f); 
        
        var fEmit = firePS.emission;
        fEmit.rateOverTime = 80; 
        
        var fTrails = firePS.trails;
        fTrails.enabled = true;
        fTrails.ratio = 0.5f; 
        fTrails.lifetime = new ParticleSystem.MinMaxCurve(0.2f);
        fTrails.widthOverTrail = new ParticleSystem.MinMaxCurve(1.0f, new AnimationCurve(new Keyframe(0, 1), new Keyframe(1, 0))); 
        
        var fTrailRen = fireRen.trailMaterial = orbMat;

        var fNoise = firePS.noise;
        fNoise.enabled = true;
        fNoise.strength = 1.0f; 
        fNoise.frequency = 1.0f;

        GameObject iceGO = new GameObject("IceParticles");
        iceGO.transform.SetParent(transform, false);
        var icePS = iceGO.AddComponent<ParticleSystem>();
        var iceRen = iceGO.GetComponent<ParticleSystemRenderer>();
        iceRen.material = orbMat;
        iceRen.renderMode = ParticleSystemRenderMode.Billboard;

        var iMain = icePS.main;
        iMain.startColor = new Color(0.5f, 0.9f, 1f, 1f); 
        iMain.startSize = new ParticleSystem.MinMaxCurve(0.05f, 0.2f); 
        iMain.startLifetime = 2.0f;
        iMain.startSpeed = 0.5f; 
        iMain.simulationSpace = ParticleSystemSimulationSpace.World;
        
        var iVol = icePS.shape;
        iVol.shapeType = ParticleSystemShapeType.Sphere;
        iVol.radius = 0.8f; 

        var iVel = icePS.velocityOverLifetime;
        iVel.enabled = true;
        iVel.y = new ParticleSystem.MinMaxCurve(-0.5f, -1.5f); 
        
        var iEmit = icePS.emission;
        iEmit.rateOverTime = 100; 
        
        var iTrails = icePS.trails;
        iTrails.enabled = true;
        iTrails.ratio = 0.2f;
        iTrails.lifetime = 0.1f; 
        iceRen.trailMaterial = orbMat;
    }
}
