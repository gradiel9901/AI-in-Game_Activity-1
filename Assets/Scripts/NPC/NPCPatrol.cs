using UnityEngine;
using UnityEngine.AI;

public class NPCPatrol : MonoBehaviour
{
    [Header("Patrol Settings")]
    [Tooltip("List of patrol points for the NPC to follow.")]
    public Transform[] waypoints;
    
    [Tooltip("Time to wait at each waypoint before moving to the next.")]
    public float waitTime = 1f;
    
    [Tooltip("Stopping distance tolerance.")]
    public float stoppingDistance = 0.5f;

    [Header("Dynamic Obstacle Handling")]
    [Tooltip("If true, the agent will wait if the path is blocked by a dynamic obstacle (like a moving wall).")]
    public bool waitForClearPath = true;

    private NavMeshAgent agent;
    private int currentWaypointIndex = 0;
    private float waitTimer;
    private bool isWaiting;
    private float pathRetryTimer = 0f;

    void Start()
    {
        agent = GetComponent<NavMeshAgent>();

        if (agent == null)
        {
            Debug.LogError("NavMeshAgent component is missing! Please add one to the NPC.");
            enabled = false;
            return;
        }

        if (waypoints == null || waypoints.Length == 0)
        {
            Debug.LogWarning("No waypoints assigned to NPC Patrol script.");
            return;
        }

        agent.autoBraking = true;
        MoveToNextWaypoint();
    }

    private Transform chaseTarget;

    public void StartChasing(Transform target)
    {
        chaseTarget = target;
        isWaiting = false; 
        agent.isStopped = false; 
    }

    public void StopChasing()
    {
        chaseTarget = null;
        if (waypoints.Length > 0)
        {
            agent.SetDestination(waypoints[currentWaypointIndex].position);
        }
    }

    void Update()
    {
        if (chaseTarget != null)
        {
            agent.SetDestination(chaseTarget.position);
        }
        else
        {
            if (waypoints.Length == 0) return;

            pathRetryTimer += Time.deltaTime;
            if (pathRetryTimer > 0.1f) 
            {
                pathRetryTimer = 0f;
                 if (agent.destination != waypoints[currentWaypointIndex].position) 
                {
                     agent.SetDestination(waypoints[currentWaypointIndex].position);
                }
            }
        }

        if (agent.pathPending) return;

        if (agent.pathStatus == NavMeshPathStatus.PathPartial || agent.pathStatus == NavMeshPathStatus.PathInvalid)
        {
            agent.isStopped = true;
            return;
        }
        else
        {
            if (agent.isStopped) 
            {
                agent.isStopped = false;
                if (chaseTarget != null)
                    agent.SetDestination(chaseTarget.position);
                else
                    agent.SetDestination(waypoints[currentWaypointIndex].position);
            }
        }

        if (chaseTarget == null && !agent.pathPending && agent.remainingDistance <= stoppingDistance)
        {
            if (!isWaiting)
            {
                isWaiting = true;
                waitTimer = waitTime;
            }
            else
            {
                waitTimer -= Time.deltaTime;
                if (waitTimer <= 0)
                {
                    isWaiting = false;
                    MoveToNextWaypoint();
                }
            }
        }
    }

    void MoveToNextWaypoint()
    {
        if (waypoints.Length == 0) return;

        agent.destination = waypoints[currentWaypointIndex].position;

        currentWaypointIndex = (currentWaypointIndex + 1) % waypoints.Length;
    }
}
