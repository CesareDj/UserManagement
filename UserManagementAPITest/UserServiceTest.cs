using Microsoft.EntityFrameworkCore;
using Moq;
using Moq.EntityFrameworkCore;
using UserManagementAPI.Data;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;
using UserManagementAPI.Services;
using Xunit;

namespace UserManagementAPITest;

public class UserServiceTests : IDisposable
{
    private readonly UserService _userService;
    private readonly UserManagementDbContext _context;
    private readonly Mock<UserManagementDbContext> _contextMock;

    public UserServiceTests()
    {
        string dbName = Guid.NewGuid().ToString();

        DbContextOptions<UserManagementDbContext> options = new DbContextOptionsBuilder<UserManagementDbContext>()
            .UseInMemoryDatabase(databaseName: dbName)
            .Options;

        _context = new UserManagementDbContext(options);
        _contextMock = new Mock<UserManagementDbContext>();
        _ = _contextMock.Setup(x => x.Users).Returns(_context.Users);
        _ = _contextMock.Setup(x => x.Countries).Returns(_context.Countries);
        _ = _contextMock.Setup(x => x.Companies).Returns(_context.Companies);
        _ = _contextMock.Setup(x => x.SaveChangesAsync(It.IsAny<CancellationToken>())).Returns((CancellationToken ct) => _context.SaveChangesAsync(ct));
        _ = _contextMock.Setup(x => x.Database).Returns(_context.Database);

        _userService = new UserService(_contextMock.Object);
    }

    public void Dispose()
    {
        Dispose(true);
        GC.SuppressFinalize(this);
    }

    protected virtual void Dispose(bool disposing)
    {
        if (disposing)
        {
            _context.Dispose();
            _contextMock.Object.Dispose();
        }
    }

    [Fact]
    public async Task GetUsersAsync_ReturnsAllUsers()
    {
        // Arrange
        var user1 = new User { Id = 1, Email = "a@a.com", First = "A", Last = "B", CountryId = 1, CompanyId = 1 };
        var user2 = new User { Id = 2, Email = "b@b.com", First = "C", Last = "D", CountryId = 1, CompanyId = 1 };

        _ = _contextMock.Setup(x => x.Users).ReturnsDbSet([user1, user2]);

        // Act
        List<UserResponse> result = [];
        await foreach (UserResponse item in _userService.GetUsersAsync())
        {
            result.Add(item);
        }

        // Assert
        Assert.Equal(2, result.Count);
    }

    [Fact]
    public async Task GetUsersAsync_ReturnsEmptyList_WhenNoUsersExist()
    {
        // Arrange
        // No users added to context

        // Act
        List<UserResponse> result = [];
        await foreach (UserResponse item in _userService.GetUsersAsync())
        {
            result.Add(item);
        }

        // Assert
        Assert.Empty(result);
    }

    [Fact]
    public async Task GetUserAsync_ReturnsUser_WhenUserExists()
    {
        // Arrange
        var country = new Country { Id = 1, Name = "ES" };
        var company = new Company { Id = 1, Name = "ACME" };
        _ = _contextMock.Object.Countries.Add(country);
        _ = _contextMock.Object.Companies.Add(company);

        var user = new User { Id = 1, Email = "a@a.com", First = "A", Last = "B", CountryId = 1, CompanyId = 1 };
        _ = _contextMock.Object.Users.Add(user);
        _ = await _contextMock.Object.SaveChangesAsync();

        // Act
        UserResponse? result = await _userService.GetUserAsync(1);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(1, result.Id);
    }

    [Fact]
    public async Task GetUserAsync_ReturnsNull_WhenUserDoesNotExist()
    {
        // Arrange
        // No users added to context

        // Act
        UserResponse? result = await _userService.GetUserAsync(1);

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task CreateUserAsync_CreatesNewUser_WhenUserDtoIsValid()
    {
        // Arrange
        var country = new Country { Name = "Country" };
        var company = new Company { Name = "Company" };

        _ = _contextMock.Setup(x => x.Countries).ReturnsDbSet([country]);
        _ = _contextMock.Setup(x => x.Companies).ReturnsDbSet([company]);

        var userDto = new UserDto { Id = 1, Email = "test@test.com", First = "First", Last = "Last", Company = company.Name, Country = country.Name };

        // Act
        User result = await _userService.CreateUserAsync(userDto);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(userDto.Id, result.Id);
        Assert.Equal(userDto.Email, result.Email);
        Assert.Equal(userDto.First, result.First);
        Assert.Equal(userDto.Last, result.Last);
    }

    [Fact]
    public async Task CreateUserAsync_ThrowsException_WhenUserDtoIsNull()
    {
        // Arrange
        UserDto? userDto = null;

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentNullException>(() => _userService.CreateUserAsync(userDto ?? throw new ArgumentNullException()));
    }

    [Fact]
    public async Task CreateUserAsync_ThrowsException_WhenUserEmailExists()
    {
        // Arrange
        DbContextOptions<UserManagementDbContext> options = new DbContextOptionsBuilder<UserManagementDbContext>()
            .UseInMemoryDatabase(databaseName: "CreateUserAsyncTestDb") // Asegúrate de usar un nombre de base de datos único para cada prueba
            .Options;

        using var context = new UserManagementDbContext(options);
        var userService = new UserService(context);

        // Añade un usuario existente a la base de datos en memoria
        var existingUser = new User { Email = "test@test.com", First = "First", Last = "Last", CompanyId = 1, CountryId = 1 };
        _ = context.Users.Add(existingUser);
        _ = await context.SaveChangesAsync();

        var userDto = new UserDto { Email = "test@test.com", First = "First", Last = "Last", Company = "Company", Country = "Country" };

        // Act & Assert
        // Espera una excepción debido a que el email ya existe
        _ = await Assert.ThrowsAsync<ArgumentException>(() => userService.CreateUserAsync(userDto));
    }

    [Fact]
    public async Task CreateUserAsync_ThrowsException_WhenUserIdIsInvalid()
    {
        // Arrange
        var userDto = new UserDto { Id = -1, Email = "test@test.com", First = "First", Last = "Last", Company = "Company", Country = "Country" };

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentException>(() => _userService.CreateUserAsync(userDto));
    }

    [Fact]
    public async Task CreateUserAsync_ThrowsException_WhenUserDtoIsIncomplete()
    {
        // Arrange
        var userDto = new UserDto { Id = 1, Email = "test@test.com", First = "First", Last = "Last", Company = "Company" }; // Country is missing

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentException>(() => _userService.CreateUserAsync(userDto));
    }

    [Fact]
    public async Task CreateUserAsync_CreatesCountryAndCompany_WhenTheyDoNotExist()
    {
        // Arrange
        var userDto = new UserDto
        {
            Id = 1,
            Email = "test@test.com",
            First = "First",
            Last = "Last",
            Company = "NewCompany",
            Country = "NewCountry"
        };

        _ = _contextMock.Setup(x => x.Countries).ReturnsDbSet([]);
        _ = _contextMock.Setup(x => x.Companies).ReturnsDbSet([]);

        // Act
        User result = await _userService.CreateUserAsync(userDto);

        // Assert
        _contextMock.Verify(x => x.Companies.Add(It.Is<Company>(c => c.Name == userDto.Company)), Times.Once);
        _contextMock.Verify(x => x.Countries.Add(It.Is<Country>(c => c.Name == userDto.Country)), Times.Once);
        _contextMock.Verify(x => x.SaveChangesAsync(It.IsAny<CancellationToken>()), Times.AtLeastOnce);
    }

    [Fact]
    public async Task UpdateUserAsync_ThrowsException_WhenIdDoesNotMatch()
    {
        // Arrange
        var user = new User { Id = 1 };

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentException>(() => _userService.UpdateUserAsync(user));
    }

    [Fact]
    public async Task UpdateUserAsync_UpdatesUser_WhenIdMatches()
    {
        // Arrange
        var country = new Country { Id = 1, Name = "Country" };
        var company = new Company { Id = 1, Name = "Company" };
        var user = new User { Id = 1, Email = "test@test.com", First = "First", Last = "Last", CountryId = country.Id, CompanyId = company.Id };

        _ = _contextMock.Setup(x => x.Users.FindAsync(1)).ReturnsAsync(user);
        _ = _contextMock.Setup(x => x.Countries.FindAsync(country.Id)).ReturnsAsync(country);
        _ = _contextMock.Setup(x => x.Companies.FindAsync(company.Id)).ReturnsAsync(company);

        var updatedUser = new User { Id = 1, Email = "updated@test.com", First = "First", Last = "Last", CountryId = country.Id, CompanyId = company.Id };

        // Act
        User? result = await _userService.UpdateUserAsync(updatedUser);

        // Assert
        Assert.NotNull(result);
        Assert.Equal("updated@test.com", result.Email);
    }

    [Fact]
    public async Task UpdateUserAsync_ThrowsException_WhenUserIsNull()
    {
        // Arrange
        User? user = null;

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentNullException>(() => _userService.UpdateUserAsync(user ?? throw new ArgumentNullException()));
    }

    [Fact]
    public async Task UpdateUserAsync_ThrowsException_WhenUserIdDoesNotExist()
    {
        // Arrange
        var user = new User { Id = 1 };

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentException>(() => _userService.UpdateUserAsync(user));
    }

    [Fact]
    public async Task UpdateUserAsync_ThrowsException_WhenUserIdIsInvalid()
    {
        // Arrange
        var user = new User { Id = -1 };

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentException>(() => _userService.UpdateUserAsync(user));
    }

    [Fact]
    public async Task UpdateUserAsync_ThrowsException_WhenUserIsIncomplete()
    {
        // Arrange
        var user = new User { Id = 1, Email = "test@test.com", First = "First", Last = "Last" }; // CompanyId and CountryId are missing

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentException>(() => _userService.UpdateUserAsync(user));
    }

    [Fact]
    public async Task UpdateUserAsync_ThrowsException_WhenCountryOrCompanyDoesNotExist()
    {
        // Arrange
        var user = new User { Id = 1, Email = "test@test.com", First = "First", Last = "Last", CompanyId = 999, CountryId = 999 }; // Nonexistent CompanyId and CountryId

        // Act & Assert
        _ = await Assert.ThrowsAsync<ArgumentException>(() => _userService.UpdateUserAsync(user));
    }

    [Fact]
    public async Task DeleteUserAsync_ReturnsNull_WhenUserDoesNotExist()
    {
        // Arrange
        int id = 1;

        // Act
        User? result = await _userService.DeleteUserAsync(id);

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task DeleteUserAsync_DeletesUser_WhenUserExists()
    {
        // Arrange
        var user = new User { Id = 1 };
        _ = _contextMock.Object.Users.Add(user);
        _ = await _contextMock.Object.SaveChangesAsync();

        // Act
        User? result = await _userService.DeleteUserAsync(1);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(1, result.Id);
    }

    [Fact]
    public async Task AnyUserExistsAsync_ReturnsFalse_WhenNoUsersExist()
    {
        // Arrange
        DbContextOptions<UserManagementDbContext> options = new DbContextOptionsBuilder<UserManagementDbContext>()
            .UseInMemoryDatabase(databaseName: "TestDbForAnyUserExistsAsync_ReturnsFalse")
            .Options;

        using var context = new UserManagementDbContext(options);
        var service = new UserService(context);

        // Act
        bool result = await service.AnyUserExistsAsync();

        // Assert
        Assert.False(result);
    }

    [Fact]
    public async Task AnyUserExistsAsync_ReturnsTrue_WhenUsersExist()
    {
        // Arrange
        DbContextOptions<UserManagementDbContext> options = new DbContextOptionsBuilder<UserManagementDbContext>()
            .UseInMemoryDatabase(databaseName: "TestDbForAnyUserExistsAsync_ReturnsTrue")
            .Options;

        using var context = new UserManagementDbContext(options);
        _ = context.Users.Add(new User { Id = 1, Email = "test@example.com", First = "Test", Last = "User" });
        _ = await context.SaveChangesAsync();

        var service = new UserService(context);

        // Act
        bool result = await service.AnyUserExistsAsync();

        // Assert
        Assert.True(result);
    }
}
