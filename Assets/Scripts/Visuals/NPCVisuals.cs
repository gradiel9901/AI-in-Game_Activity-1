using UnityEngine;

public class NPCVisuals : MonoBehaviour
{
    [Header("Visual Settings")]
    public Color energyColor = new Color(0.2f, 0.6f, 1.0f); 

    void Start()
    {
        ApplyFrostSkin();
        CreateLightningParticles();
    }

    void ApplyFrostSkin()
    {
        Renderer ren = GetComponentInChildren<Renderer>();
        if (ren == null)
        {
            Debug.LogWarning("NPCVisuals: No Renderer found on NPC to apply Frost Skin!");
            return;
        }

        Shader s = Shader.Find("Custom/FrostShield"); 
        if (s == null) s = Shader.Find("Standard");

        Material mat = new Material(s);
        mat.SetColor("_MainColor", new Color(0.5f, 0.8f, 1.0f, 0.5f)); 
        mat.SetColor("_RimColor", Color.white);
        
        ren.material = mat;
    }

    void CreateLightningParticles()
    {
        ParticleSystem ps = GetComponent<ParticleSystem>();
        if (ps == null) ps = gameObject.AddComponent<ParticleSystem>();

        var main = ps.main;
        main.startLifetime = 0.4f; 
        main.startSpeed = 0f;
        
        main.startSize3D = true;
        main.startSizeX = 0.3f; 
        main.startSizeY = 3.0f; 
        main.startSizeZ = 1.0f;
        
        main.startRotation3D = true;
        main.startRotationZ = new ParticleSystem.MinMaxCurve(0f, 360f * Mathf.Deg2Rad);
        
        main.startColor = Color.white;
        main.simulationSpace = ParticleSystemSimulationSpace.World; 

        var emission = ps.emission;
        emission.rateOverTime = 10; 

        var shape = ps.shape;
        
        Renderer ren = GetComponentInChildren<Renderer>();
        if (ren is SkinnedMeshRenderer smr)
        {
            shape.shapeType = ParticleSystemShapeType.SkinnedMeshRenderer;
            shape.skinnedMeshRenderer = smr;
            shape.useMeshColors = false; 
        }
        else if (ren is MeshRenderer mr)
        {
            shape.shapeType = ParticleSystemShapeType.MeshRenderer;
            shape.meshRenderer = mr;
        }
        else
        {
             shape.shapeType = ParticleSystemShapeType.Box;
        }
        
        ParticleSystemRenderer psr = GetComponent<ParticleSystemRenderer>();
        psr.renderMode = ParticleSystemRenderMode.Billboard;
        
        Shader boltShader = Shader.Find("Custom/LightningParticle");
        if (boltShader == null) boltShader = Shader.Find("Particles/Standard Unlit");
        
        Material pMat = new Material(boltShader);
        psr.material = pMat;
        
        var sol = ps.sizeOverLifetime;
        sol.enabled = true;
        AnimationCurve curve = new AnimationCurve();
        curve.AddKey(0.0f, 0.0f);
        curve.AddKey(0.2f, 1.0f); 
        curve.AddKey(1.0f, 0.0f); 
        sol.size = new ParticleSystem.MinMaxCurve(1.0f, curve);
        
        var rol = ps.rotationOverLifetime;
        rol.enabled = false;
    }
}
