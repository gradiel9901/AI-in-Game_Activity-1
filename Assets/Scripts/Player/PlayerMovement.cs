using UnityEngine;
using UnityEngine.AI;

[RequireComponent(typeof(NavMeshAgent))]
public class PlayerMovement : MonoBehaviour
{
    private NavMeshAgent agent;
    private Camera cam;

    void Start()
    {
        agent = GetComponent<NavMeshAgent>();
        cam = Camera.main;

        if (cam == null)
        {
            Debug.LogError("PlayerMovement: No Main Camera found! Tag your camera as 'MainCamera'.");
        }
    }

    void Update()
    {
        if (Input.GetMouseButtonDown(1))
        {
            MoveToCursor();
        }
    }

    void MoveToCursor()
    {
        if (cam == null) return;

        Ray ray = cam.ScreenPointToRay(Input.mousePosition);
        RaycastHit hit;

        if (Physics.Raycast(ray, out hit))
        {
            agent.SetDestination(hit.point);
        }
    }
}
