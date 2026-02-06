using UnityEngine;

public class WallVisuals : MonoBehaviour
{
    void Start()
    {
        Renderer ren = GetComponent<Renderer>();
        if (ren == null) return;

        Shader s = Shader.Find("Custom/WetWall");
        if (s == null) s = Shader.Find("Standard");

        Material mat = new Material(s);
        mat.color = new Color(0.6f, 0.2f, 0.1f); 
        
        ren.material = mat;
    }
}
