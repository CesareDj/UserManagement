using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using UserManagementAPI.DTOs;
using UserManagementAPI.Models;
using UserManagementAPI.Services;

namespace UserManagementAPI.Controllers;

[ApiController]
[Authorize]
[Route("[controller]")]
public class CountriesController(ICountryService countryService) : ControllerBase
{
    private readonly ICountryService _countryService = countryService;

    // GET: api/Countries
    [HttpGet]
    public IAsyncEnumerable<CountryResponse> GetCountriesAsync() => _countryService.GetCountriesAsync();

    // GET: api/Countries/5
    [HttpGet("{id}")]
    public async Task<ActionResult<CountryResponse>> GetCountryAsync(int id)
    {
        CountryResponse? country = await _countryService.GetCountryAsync(id).ConfigureAwait(false);

        return country == null ? (ActionResult<CountryResponse>)NotFound() : (ActionResult<CountryResponse>)country;
    }

    // POST: api/Countries
    [HttpPost]
    public async Task<ActionResult<Country>> PostCountryAsync(Country country)
    {
        Country createdCountry = await _countryService.CreateCountryAsync(country).ConfigureAwait(false);

        return CreatedAtAction(nameof(GetCountryAsync), new { id = createdCountry.Id }, createdCountry);
    }

    // PUT: api/Countries/5
    [HttpPut]
    public async Task<IActionResult> PutCountryAsync(Country country)
    {
        Country? updatedCountry = await _countryService.UpdateCountryAsync(country).ConfigureAwait(false);

        return updatedCountry == null ? BadRequest() : NoContent();
    }

    // DELETE: api/Countries/5
    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteCountryAsync(int id)
    {
        Country? country = await _countryService.DeleteCountryAsync(id).ConfigureAwait(false);

        return country == null ? NotFound() : NoContent();
    }
}
