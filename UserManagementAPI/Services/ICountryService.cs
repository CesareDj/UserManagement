using UserManagementAPI.DTOs;
using UserManagementAPI.Models;

namespace UserManagementAPI.Services;

public interface ICountryService
{
    public IAsyncEnumerable<CountryResponse> GetCountriesAsync();
    public Task<CountryResponse?> GetCountryAsync(int id);
    public Task<Country> CreateCountryAsync(Country country);
    public Task<Country?> UpdateCountryAsync(Country country);
    public Task<Country?> DeleteCountryAsync(int id);
}
