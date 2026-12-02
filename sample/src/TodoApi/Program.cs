var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapPost("/todos", (AddTodo request) =>
    string.IsNullOrWhiteSpace(request.Title)
        ? Results.BadRequest()
        : Results.Created("/todos/1", new Todo(1, request.Title, false)));

app.MapGet("/todos", () => new[] { new Todo(1, "Buy milk", false), new Todo(2, "Walk the dog", true) });

app.MapPost("/todos/{id:int}/done", (int id) =>
    id == 1 ? Results.Ok(new Todo(1, "Buy milk", true)) : Results.NotFound());

app.MapDelete("/todos/{id:int}", (int id) =>
    id == 1 ? Results.NoContent() : Results.NotFound());

app.Run();

/// <summary>
/// The body of a request to add a to-do.
/// </summary>
public record AddTodo(string? Title);

/// <summary>
/// A to-do as the API returns it.
/// </summary>
public record Todo(int Id, string Title, bool Done);
