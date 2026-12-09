using Microsoft.EntityFrameworkCore;
using Moq;

namespace UserManagementAPITest;

public static class MockDbSetExtensions
{
    public static Mock<DbSet<T>> BuildMockDbSet<T>(this IQueryable<T> data) where T : class
    {
        ArgumentNullException.ThrowIfNull(data);

        var mockSet = new Mock<DbSet<T>>();
        _ = mockSet.As<IQueryable<T>>().Setup(m => m.Provider).Returns(data.Provider);
        _ = mockSet.As<IQueryable<T>>().Setup(m => m.Expression).Returns(data.Expression);
        _ = mockSet.As<IQueryable<T>>().Setup(m => m.ElementType).Returns(data.ElementType);
        _ = mockSet.As<IQueryable<T>>().Setup(m => m.GetEnumerator()).Returns(data.GetEnumerator());
        return mockSet;
    }
}
