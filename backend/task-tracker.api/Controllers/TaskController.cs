using Microsoft.AspNetCore.Mvc;
using TaskTracker.Api.DTOs;
using TaskTracker.Api.Services;

namespace TaskTracker.Api.Controllers;

[ApiController]
[Route("tasks")]
public class TasksController : ControllerBase
{
    private readonly ITaskService _taskService;

    public TasksController(ITaskService taskService)
    {
        _taskService = taskService;
    }

    /// <summary>
    /// Helper method to extract the session ID from the current HTTP context
    /// Ensures session is loaded and initialized
    /// </summary>
    private string GetSessionId()
    {
        // Access session to ensure it's loaded/created
        HttpContext.Session.SetString("init", "true");
        return HttpContext.Session.Id;
    }

    // GET /tasks
    [HttpGet]
    public IActionResult GetAllTasks()
    {
        var sessionId = GetSessionId();
        var tasks = _taskService.GetAllTasks(sessionId);
        return Ok(tasks);
    }

    // POST /tasks
    [HttpPost]
    public IActionResult CreateTask([FromBody] CreateTaskDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Title))
            return BadRequest("Title is required");

        var sessionId = GetSessionId();
        var task = _taskService.AddTask(dto.Title, sessionId);
        return CreatedAtAction(nameof(GetAllTasks), new { id = task.Id }, task);
    }

    // PUT /tasks/{id}/complete
    [HttpPut("{id}/complete")]
    public IActionResult CompleteTask(int id)
    {
        var sessionId = GetSessionId();
        var success = _taskService.ToggleTaskCompletion(id, sessionId);
        if (!success)
            return NotFound($"Task with id {id} not found");

        return NoContent();
    }

    // DELETE /tasks/{id}
    [HttpDelete("{id}")]
    public IActionResult DeleteTask(int id)
    {
        var sessionId = GetSessionId();
        var success = _taskService.DeleteTask(id, sessionId);
        if (!success)
            return NotFound($"Task with id {id} not found");

        return NoContent();
    }
}