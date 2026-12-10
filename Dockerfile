# --- Build ---
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY RestaurantFlow.sln ./
COPY RestaurantFlow.Api/RestaurantFlow.Api.csproj RestaurantFlow.Api/
COPY RestaurantFlow.Application/RestaurantFlow.Application.csproj RestaurantFlow.Application/
COPY RestaurantFlow.Domain/RestaurantFlow.Domain.csproj RestaurantFlow.Domain/
COPY RestaurantFlow.Infrastructure/RestaurantFlow.Infrastructure.csproj RestaurantFlow.Infrastructure/
RUN dotnet restore RestaurantFlow.Api/RestaurantFlow.Api.csproj
COPY . .
RUN dotnet publish RestaurantFlow.Api/RestaurantFlow.Api.csproj -c Release -o /app --no-restore

# --- Runtime ---
FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
RUN mkdir -p /app/data && chown -R app:app /app/data
USER app
ENV ASPNETCORE_HTTP_PORTS=8080 \
    ConnectionStrings__DefaultConnection="Data Source=/app/data/restaurantflow.db"
EXPOSE 8080
ENTRYPOINT ["dotnet", "RestaurantFlow.Api.dll"]
