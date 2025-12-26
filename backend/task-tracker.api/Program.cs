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
    options.Cookie.SameSite = SameSiteMode.None; // CRITICAL: Required for cross-site requests in Azure
    options.Cookie.SecurePolicy = CookieSecurePolicy.Always; // HTTPS only in production
    options.Cookie.Name = ".TaskTracker.Session"; // Custom name for debugging
});

// Add CORS - Read allowed origins from appsettings AND environment
var allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() 
                     ?? Array.Empty<string>();

// Also check environment variable for additional origins (useful for Azure deployment)
var envCorsOrigins = builder.Configuration["CORS_ORIGINS"];
if (!string.IsNullOrEmpty(envCorsOrigins))
{
    var envOrigins = envCorsOrigins.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
    allowedOrigins = allowedOrigins.Concat(envOrigins).Distinct().ToArray();
}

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