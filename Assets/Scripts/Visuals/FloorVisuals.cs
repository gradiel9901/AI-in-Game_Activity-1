using UnityEngine;

public class FloorVisuals : MonoBehaviour
{
    void Start()
    {
        Renderer ren = GetComponent<Renderer>();
        if (ren == null) return;

        Shader s = Shader.Find("Custom/WetFloor");
        if (s == null) s = Shader.Find("Standard");

        Material mat = new Material(s);
        mat.color = new Color(0.35f, 0.25f, 0.15f); 
        
        ren.material = mat;
    }
}
