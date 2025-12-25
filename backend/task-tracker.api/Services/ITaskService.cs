using TaskTracker.Api.Models;

namespace TaskTracker.Api.Services;

public interface ITaskService
{
    List<TaskItem> GetAllTasks();
    TaskItem? GetTaskById(int id);
    TaskItem AddTask(string title);
    bool CompleteTask(int id);
}   