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

    // GET /tasks
    [HttpGet]
    public IActionResult GetAllTasks()
    {
        var tasks = _taskService.GetAllTasks();
        return Ok(tasks);
    }

    // POST /tasks
    [HttpPost]
    public IActionResult CreateTask([FromBody] CreateTaskDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Title))
            return BadRequest("Title is required");

        var task = _taskService.AddTask(dto.Title);
        return CreatedAtAction(nameof(GetAllTasks), new { id = task.Id }, task);
    }

    // PUT /tasks/{id}/complete
    [HttpPut("{id}/complete")]
    public IActionResult CompleteTask(int id)
    {
        var success = _taskService.CompleteTask(id);
        if (!success)
            return NotFound($"Task with id {id} not found");

        return NoContent();
    }
}