FROM node:22-bookworm-slim AS web
WORKDIR /src/frontend
COPY frontend/package*.json ./
RUN npm ci
COPY frontend/ ./
COPY images/ /src/images/
RUN VITE_API_BASE_URL=/ npm run build

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS api
WORKDIR /src
COPY backend/backend.csproj ./
RUN dotnet restore backend.csproj
COPY backend/ ./
RUN dotnet publish backend.csproj --no-restore -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=api /app/publish ./
COPY --from=web /src/frontend/dist ./wwwroot/
EXPOSE 10000
ENTRYPOINT ["sh", "-c", "exec dotnet backend.dll --urls http://0.0.0.0:${PORT:-10000}"]
