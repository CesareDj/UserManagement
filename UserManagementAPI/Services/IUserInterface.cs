using UserManagementAPI.DTOs;
using UserManagementAPI.Models;

namespace UserManagementAPI.Services;

public interface IUserService
{
    public Task<bool> AnyUserExistsAsync();
    public IAsyncEnumerable<UserResponse> GetUsersAsync();
    public Task<UserResponse?> GetUserAsync(int id);
    public Task<User> CreateUserAsync(UserDto userDto);
    public Task<IReadOnlyList<User>> CreateUsersAsync(IEnumerable<UserDto> userDtos);
    public Task<User?> UpdateUserAsync(User user);
    public Task<User?> DeleteUserAsync(int id);
}
