using TaskTracker.Api.Services;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllers();

// Add Swagger/OpenAPI
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Register TaskService as Singleton (keeps data in memory during app lifetime)
builder.Services.AddSingleton<ITaskService, TaskService>();

// Add Session services with configuration
builder.Services.AddDistributedMemoryCache(); // Required for session storage
builder.Services.AddSession(options =>
{
    options.IdleTimeout = TimeSpan.FromMinutes(30); // Session timeout
    options.Cookie.HttpOnly = true; // Security: prevent JavaScript access
    options.Cookie.IsEssential = true; // Required for GDPR compliance
    options.Cookie.SameSite = SameSiteMode.Lax; // Allow same-site cross-origin (works with HTTP)
    options.Cookie.SecurePolicy = CookieSecurePolicy.None; // Allow HTTP in development
});

// Add CORS - Read allowed origins from appsettings
var allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() 
                     ?? Array.Empty<string>();

builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAngular", policy =>
    {
        policy.WithOrigins(allowedOrigins)
              .AllowAnyHeader()
              .AllowAnyMethod()
              .AllowCredentials(); // Required for session cookies
    });
});

var app = builder.Build();

// Configure the HTTP request pipeline
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(options =>
    {
        options.SwaggerEndpoint("/swagger/v1/swagger.json", "Task Tracker API v1");
        options.RoutePrefix = string.Empty; // Swagger UI at root (http://localhost:5089)
    });
}

app.UseCors("AllowAngular");
app.UseHttpsRedirection();

// Enable session middleware (must be after CORS and before MapControllers)
app.UseSession();

app.MapControllers();

app.Run();