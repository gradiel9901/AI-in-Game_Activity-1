using UnityEngine;

public class MovingWall : MonoBehaviour
{
    [Header("Movement Settings")]
    [Tooltip("Starting specific coordinate.")]
    public Vector3 pointA = new Vector3(16.2f, 1f, 3.67f);

    [Tooltip("Ending specific coordinate.")]
    public Vector3 pointB = new Vector3(21.33f, 1f, 3.67f);

    [Tooltip("Movement speed.")]
    public float speed = 2.0f;

    [Tooltip("Wait time at each end point.")]
    public float waitTime = 1.0f;

    private Vector3 targetPos;
    private float waitTimer;
    private bool isWaiting;

    void Start()
    {
        transform.position = pointA;
        targetPos = pointB;
    }

    void Update()
    {
        if (isWaiting)
        {
            waitTimer -= Time.deltaTime;
            if (waitTimer <= 0)
            {
                isWaiting = false;
            }
            return;
        }

        transform.position = Vector3.MoveTowards(transform.position, targetPos, speed * Time.deltaTime);

        if (Vector3.Distance(transform.position, targetPos) < 0.01f)
        {
            transform.position = targetPos;
            
            isWaiting = true;
            waitTimer = waitTime;

            if (Vector3.Distance(targetPos, pointA) < 0.1f)
            {
                targetPos = pointB;
            }
            else
            {
                targetPos = pointA;
            }
        }
    }
    
    private void OnDrawGizmos()
    {
        Gizmos.color = Color.yellow;
        Gizmos.DrawSphere(pointA, 0.2f);
        Gizmos.DrawSphere(pointB, 0.2f);
        Gizmos.DrawLine(pointA, pointB);
    }
}
