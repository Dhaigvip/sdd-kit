using System.Net;
using System.Net.Http.Json;
using System.Text;
using Microsoft.AspNetCore.Mvc.Testing;

namespace TodoApi.Tests;

/// <summary>
/// End-to-end tests of the to-do API, one per requirement in the to-do spec.
/// </summary>
public class TodoApiTests(WebApplicationFactory<Program> factory) : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient client = factory.CreateClient();

    [Fact]
    [Trait("Requirement", "TODO-001")]
    public async Task AddingATodoReturnsItOpen()
    {
        var response = await client.PostAsJsonAsync("/todos", new { title = "Buy milk" });
        var todo = await response.Content.ReadFromJsonAsync<Todo>();

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        Assert.NotNull(todo);
        Assert.Equal("Buy milk", todo.Title);
        Assert.False(todo.Done);
    }

    [Theory]
    [Trait("Requirement", "TODO-002")]
    [InlineData("{}")]
    [InlineData("""{"title":""}""")]
    [InlineData("""{"title":"   "}""")]
    public async Task AddingATodoWithoutATitleIsRejected(string body)
    {
        using var content = new StringContent(body, Encoding.UTF8, "application/json");
        var response = await client.PostAsync("/todos", content);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    [Trait("Requirement", "TODO-003")]
    public async Task ListingReturnsAllTodos()
    {
        var todos = await client.GetFromJsonAsync<Todo[]>("/todos");

        Assert.NotNull(todos);
        Assert.NotEmpty(todos);
    }

    [Fact]
    [Trait("Requirement", "TODO-004")]
    public async Task MarkingATodoDoneReturnsItDone()
    {
        var response = await client.PostAsync("/todos/1/done", null);
        var todo = await response.Content.ReadFromJsonAsync<Todo>();
        var unknownResponse = await client.PostAsync("/todos/999/done", null);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.NotNull(todo);
        Assert.True(todo.Done);
        Assert.Equal(HttpStatusCode.NotFound, unknownResponse.StatusCode);
    }

    [Fact]
    [Trait("Requirement", "TODO-005")]
    public async Task DeletingATodoRemovesIt()
    {
        var response = await client.DeleteAsync("/todos/1");
        var unknownResponse = await client.DeleteAsync("/todos/999");

        Assert.Equal(HttpStatusCode.NoContent, response.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, unknownResponse.StatusCode);
    }
}
