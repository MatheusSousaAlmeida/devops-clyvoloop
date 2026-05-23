FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY ClyvoLoop/ClyvoLoop.csproj ClyvoLoop/
RUN dotnet restore ClyvoLoop/ClyvoLoop.csproj

COPY ClyvoLoop/ ClyvoLoop/
WORKDIR /src/ClyvoLoop
RUN dotnet publish ClyvoLoop.csproj -c Release -o /app/publish --no-restore


FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser

COPY --from=build /app/publish .
RUN chown -R appuser:appgroup /app

USER appuser

EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production

ENTRYPOINT ["dotnet", "ClyvoLoop.dll"]