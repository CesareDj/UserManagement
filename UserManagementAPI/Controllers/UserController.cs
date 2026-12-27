using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;
using UserManagementAPI.Services;

namespace UserManagementAPI.Controllers;

[ApiController]
[Authorize]
[Route("[controller]")]
public class UsersController(IUserService userService) : ControllerBase
{
    private readonly IUserService _userService = userService;

    // GET: api/Users
    [HttpGet]
    public IAsyncEnumerable<UserResponse> GetUsersAsync() => _userService.GetUsersAsync();

    // GET: api/Users/5
    [HttpGet("{id}")]
    public async Task<ActionResult<UserResponse>> GetUserAsync(int id)
    {
        UserResponse? user = await _userService.GetUserAsync(id).ConfigureAwait(false);

        return user == null ? (ActionResult<UserResponse>)NotFound() : (ActionResult<UserResponse>)user;
    }

    // POST: api/Users
    [HttpPost]
    public async Task<ActionResult<UserResponse>> PostUserAsync(UserDto userDto)
    {
        User user = await _userService.CreateUserAsync(userDto).ConfigureAwait(false);

        UserResponse? created = await _userService.GetUserAsync(user.Id).ConfigureAwait(false);

        return created == null
            ? (ActionResult<UserResponse>)Problem()
            : (ActionResult<UserResponse>)CreatedAtAction(nameof(GetUserAsync), new { id = created.Id }, created);
    }

    // PUT: api/Users
    [HttpPut]
    public async Task<IActionResult> PutUserAsync(User user)
    {
        User? updatedUser = await _userService.UpdateUserAsync(user).ConfigureAwait(false);

        return updatedUser == null ? BadRequest() : NoContent();
    }

    // DELETE: api/Users/5
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteUserAsync(int id)
    {
        User? user = await _userService.DeleteUserAsync(id).ConfigureAwait(false);

        return user == null ? NotFound() : NoContent();
    }
}
