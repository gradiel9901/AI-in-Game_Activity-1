using UnityEngine;

public class NPCVision : MonoBehaviour
{
    [Header("Targeting")]
    [Tooltip("The player to detect. Will auto-find by tag 'Player' if empty.")]
    public Transform player;

    [Tooltip("Point from which the NPC sees (e.g., eyes). Defaults to transform if empty.")]
    public Transform eyePoint;

    [Header("Detection Settings")]
    [Tooltip("How far the NPC can see.")]
    public float detectionRadius = 10f;

    [Tooltip("The viewing angle (cone) in degrees.")]
    [Range(0, 360)]
    public float viewAngle = 90f;

    [Tooltip("Layers that block the NPC's vision (walls, obstacles).")]
    public LayerMask obstacleMask;

    [Header("Suspicion Settings")]
    [Tooltip("Time in seconds inside the cone to confirm detection.")]
    public float timeToDetect = 2.0f;

    [Tooltip("How fast suspicion drops when player matches no criteria.")]
    public float suspicionDecay = 1.0f;

    [Header("Status (Read-Only)")]
    [SerializeField] private float currentSuspicion = 0f;
    [SerializeField] private bool isDetected = false;

    public bool IsDetected => isDetected;

    private NPCPatrol patrolScript;

    void Start()
    {
        patrolScript = GetComponent<NPCPatrol>();
        if (patrolScript == null) Debug.LogError("NPCVision: No NPCPatrol script found on this object!");

        if (player == null)
        {
            GameObject p = GameObject.FindGameObjectWithTag("Player");
            if (p != null) player = p.transform;
        }

        if (eyePoint == null)
        {
            eyePoint = transform;
        }
    }

    void Update()
    {
        if (player == null) return;

        bool canSeePlayer = CheckVisibility();

        if (canSeePlayer)
        {
            currentSuspicion += Time.deltaTime;
        }
        else
        {
            currentSuspicion -= Time.deltaTime * suspicionDecay;
        }

        currentSuspicion = Mathf.Clamp(currentSuspicion, 0, timeToDetect);

        if (currentSuspicion >= timeToDetect)
        {
            if (!isDetected)
            {
                isDetected = true;
                OnDetected();
            }
        }
        else if (isDetected && currentSuspicion <= 0)
        {
            isDetected = false;
            OnLostPlayer();
        }
    }

    private bool CheckVisibility()
    {
        float distToPlayer = Vector3.Distance(eyePoint.position, player.position);
        if (distToPlayer > detectionRadius) return false;

        Vector3 dirToPlayer = (player.position - eyePoint.position).normalized;
        if (Vector3.Angle(eyePoint.forward, dirToPlayer) > viewAngle / 2) return false;

        if (Physics.Linecast(eyePoint.position, player.position, obstacleMask))
        {
            return false;
        }

        return true;
    }

    private void OnDetected()
    {
        Debug.Log($"<color=red><b>{name} detected the Player!</b></color>");
        if (patrolScript != null) patrolScript.StartChasing(player);
    }

    private void OnLostPlayer()
    {
        Debug.Log($"<color=yellow>{name} lost sight of the Player.</color>");
        if (patrolScript != null) patrolScript.StopChasing();
    }

    private void OnDrawGizmos()
    {
        Transform origin = (eyePoint != null) ? eyePoint : transform;

        Gizmos.color = isDetected ? Color.red : Color.yellow;
        Gizmos.DrawWireSphere(origin.position, detectionRadius);

        Vector3 leftDir = Quaternion.Euler(0, -viewAngle / 2, 0) * origin.forward;
        Vector3 rightDir = Quaternion.Euler(0, viewAngle / 2, 0) * origin.forward;

        Gizmos.color = Color.blue;
        Gizmos.DrawLine(origin.position, origin.position + leftDir * detectionRadius);
        Gizmos.DrawLine(origin.position, origin.position + rightDir * detectionRadius);

        if (player != null && !isDetected) 
        {
            if (Vector3.Distance(origin.position, player.position) <= detectionRadius)
            Gizmos.DrawLine(origin.position, player.position);
        }
    }
}
