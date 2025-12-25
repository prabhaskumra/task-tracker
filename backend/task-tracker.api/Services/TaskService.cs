using TaskTracker.Api.Models;

namespace TaskTracker.Api.Services;

public class TaskService : ITaskService
{
    private readonly List<TaskItem> _tasks = new();
    private int _nextId = 1;

    public List<TaskItem> GetAllTasks()
    {
        return _tasks;
    }

    public TaskItem? GetTaskById(int id)
    {
        return _tasks.FirstOrDefault(t => t.Id == id);
    }

    public TaskItem AddTask(string title)
    {
        var task = new TaskItem
        {
            Id = _nextId++,
            Title = title,
            IsCompleted = false
        };
        
        _tasks.Add(task);
        return task;
    }

    public bool CompleteTask(int id)
    {
        var task = GetTaskById(id);
        if (task == null)
            return false;

        task.IsCompleted = true;
        return true;
    }
}