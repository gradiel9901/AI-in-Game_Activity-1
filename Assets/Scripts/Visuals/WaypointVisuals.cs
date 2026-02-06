using UnityEngine;

public class WaypointVisuals : MonoBehaviour
{
    [Header("Settings")]
    public Color energyColor = new Color(0f, 1f, 1f); 
    public float sphereSize = 0.5f;

    void Start()
    {
        SetupMesh();
        SetupMaterial();
        SetupParticles();
    }

    void SetupMesh()
    {
        MeshFilter mf = GetComponent<MeshFilter>();
        if (mf == null)
        {
            mf = gameObject.AddComponent<MeshFilter>();
            GameObject tempSphere = GameObject.CreatePrimitive(PrimitiveType.Sphere);
            mf.mesh = tempSphere.GetComponent<MeshFilter>().mesh;
            Destroy(tempSphere);
        }

        MeshRenderer mr = GetComponent<MeshRenderer>();
        if (mr == null)
        {
            mr = gameObject.AddComponent<MeshRenderer>();
        }

        transform.localScale = Vector3.one * sphereSize;
    }

    void SetupMaterial()
    {
        MeshRenderer mr = GetComponent<MeshRenderer>();
        
        Shader shader = Shader.Find("Custom/EnergyGlow");
        if (shader == null)
        {
            Debug.LogWarning("WaypointVisuals: Custom/EnergyGlow shader not found! Using Standard.");
            shader = Shader.Find("Standard");
        }

        Material mat = new Material(shader);
        mat.SetColor("_GlowColor", energyColor);
        mr.material = mat;
    }

    void SetupParticles()
    {
        ParticleSystem ps = GetComponent<ParticleSystem>();
        if (ps == null)
        {
            ps = gameObject.AddComponent<ParticleSystem>();
        }

        var main = ps.main;
        main.startLifetime = 1.0f;
        main.startSpeed = 0.5f;
        main.startSize = 0.1f;
        main.startColor = energyColor;
        main.maxParticles = 50;

        var emission = ps.emission;
        emission.rateOverTime = 20;

        var shape = ps.shape;
        shape.shapeType = ParticleSystemShapeType.Sphere;
        shape.radius = sphereSize;

        ParticleSystemRenderer psr = GetComponent<ParticleSystemRenderer>();
        
        Shader orbShader = Shader.Find("Custom/OrbParticle");
        if (orbShader == null) orbShader = Shader.Find("Particles/Standard Unlit");
        
        Material particleMat = new Material(orbShader);
        psr.material = particleMat;
    }
}
