using System.Collections.Concurrent;
using TaskTracker.Api.Models;

namespace TaskTracker.Api.Services;

public class TaskService : ITaskService
{
    // Thread-safe dictionary for session-based task storage
    private readonly ConcurrentDictionary<string, List<TaskItem>> _sessionTasks = new();
    private readonly ConcurrentDictionary<string, int> _sessionNextIds = new();

    public List<TaskItem> GetAllTasks(string sessionId)
    {
        // GetOrAdd is thread-safe and atomic
        return _sessionTasks.GetOrAdd(sessionId, _ => new List<TaskItem>());
    }

    public TaskItem? GetTaskById(int id, string sessionId)
    {
        var tasks = GetAllTasks(sessionId);
        
        lock (tasks)
        {
            return tasks.FirstOrDefault(t => t.Id == id);
        }
    }

    public TaskItem AddTask(string title, string sessionId)
    {
        var tasks = _sessionTasks.GetOrAdd(sessionId, _ => new List<TaskItem>());
        var nextId = _sessionNextIds.AddOrUpdate(sessionId, 1, (_, current) => current + 1);
        
        var task = new TaskItem
        {
            Id = nextId,
            Title = title,
            IsCompleted = false
        };
        
        // Lock on the specific session's task list for modifications
        lock (tasks)
        {
            // Insert at the beginning (index 0) so new tasks appear at the top
            tasks.Insert(0, task);
        }
        
        return task;
    }

    public bool ToggleTaskCompletion(int id, string sessionId)
    {
        var task = GetTaskById(id, sessionId);
        if (task == null)
            return false;

        // Toggle between completed and incomplete
        task.IsCompleted = !task.IsCompleted;
        return true;
    }

    public bool DeleteTask(int id, string sessionId)
    {
        var tasks = GetAllTasks(sessionId);
        
        lock (tasks)
        {
            var task = tasks.FirstOrDefault(t => t.Id == id);
            if (task == null)
                return false;
                
            return tasks.Remove(task);
        }
    }
}