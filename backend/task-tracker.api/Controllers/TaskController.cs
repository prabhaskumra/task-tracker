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

    private string GetClientId()
    {
        if (HttpContext.Request.Headers.TryGetValue("X-Client-ID", out var clientId) && !string.IsNullOrEmpty(clientId))
        {
            return clientId.ToString();
        }
        
        throw new InvalidOperationException("X-Client-ID header is required");
    }

    // GET /tasks
    [HttpGet]
    public IActionResult GetAllTasks()
    {
        var clientId = GetClientId();
        var tasks = _taskService.GetAllTasks(clientId);
        return Ok(tasks);
    }

    // POST /tasks
    [HttpPost]
    public IActionResult CreateTask([FromBody] CreateTaskDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Title))
            return BadRequest("Title is required");

        var clientId = GetClientId();
        var task = _taskService.AddTask(dto.Title, clientId);
        return CreatedAtAction(nameof(GetAllTasks), new { id = task.Id }, task);
    }

    // PUT /tasks/{id}/complete
    [HttpPut("{id}/complete")]
    public IActionResult CompleteTask(int id)
    {
        var clientId = GetClientId();
        var success = _taskService.ToggleTaskCompletion(id, clientId);
        
        if (!success)
            return NotFound($"Task with id {id} not found");

        return NoContent();
    }

    // DELETE /tasks/{id}
    [HttpDelete("{id}")]
    public IActionResult DeleteTask(int id)
    {
        var clientId = GetClientId();
        var success = _taskService.DeleteTask(id, clientId);
        
        if (!success)
            return NotFound($"Task with id {id} not found");

        return NoContent();
    }
}