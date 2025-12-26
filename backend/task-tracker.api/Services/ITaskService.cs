using TaskTracker.Api.Models;

namespace TaskTracker.Api.Services;

public interface ITaskService
{
    List<TaskItem> GetAllTasks(string sessionId);
    TaskItem? GetTaskById(int id, string sessionId);
    TaskItem AddTask(string title, string sessionId);
    bool ToggleTaskCompletion(int id, string sessionId);
    bool DeleteTask(int id, string sessionId);
}   