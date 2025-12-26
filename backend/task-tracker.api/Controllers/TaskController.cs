using Microsoft.AspNetCore.Mvc;
using TaskTracker.Api.DTOs;
using TaskTracker.Api.Services;

namespace TaskTracker.Api.Controllers;

[ApiController]
[Route("tasks")]
public class TasksController : ControllerBase
{
    private readonly ITaskService _taskService;
    private readonly ILogger<TasksController> _logger;

    public TasksController(ITaskService taskService, ILogger<TasksController> logger)
    {
        _taskService = taskService;
        _logger = logger;
    }

    /// <summary>
    /// Helper method to extract the session ID from the current HTTP context
    /// Uses custom header if available, otherwise falls back to session
    /// </summary>
    private string GetSessionId()
    {
        // Try to get client ID from custom header first (more reliable than cookies)
        if (HttpContext.Request.Headers.TryGetValue("X-Client-ID", out var clientId) && !string.IsNullOrEmpty(clientId))
        {
            return clientId.ToString();
        }
        
        // Fallback to session cookie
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