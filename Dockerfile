# Build and run the POS API in a container (used by docker-compose.yml)
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src
COPY UAS_POS_CLARA.csproj ./
RUN dotnet restore
COPY . ./
RUN dotnet publish UAS_POS_CLARA.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:9.0
WORKDIR /app
COPY --from=build /app ./
ENV ASPNETCORE_URLS=http://+:8080 \
    ASPNETCORE_ENVIRONMENT=Development
EXPOSE 8080
ENTRYPOINT ["dotnet", "UAS_POS_CLARA.dll"]
