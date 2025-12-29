# Task Tracker

A modern task management application built with Angular and ASP.NET Core, featuring a beautiful UI and seamless deployment to Azure.

## 🏗️ Architecture

- **Frontend**: Angular 21 with Material Design
- **Backend**: ASP.NET Core 9.0 Web API
- **Deployment**: Azure App Services with automated CI/CD

## 📁 Project Structure

```
task-tracker/
├── backend/
│   └── task-tracker.api/        # ASP.NET Core Web API
│       ├── Controllers/          # API endpoints
│       ├── Models/              # Data models
│       ├── Services/            # Business logic
│       └── Program.cs           # App configuration
├── clients/
│   └── task-tracker.web/        # Angular application
│       ├── src/
│       │   ├── app/
│       │   │   ├── components/  # UI components
│       │   │   ├── services/    # Angular services
│       │   │   └── models/      # TypeScript models
│       │   └── environments/    # Environment configs
│       └── angular.json
├── deployment/                   # Azure deployment scripts
│   ├── azure-setup.sh           # Infrastructure setup
│   ├── deploy-backend.sh        # Backend deployment
│   ├── deploy-frontend.sh       # Frontend deployment
│   ├── deploy-all.sh            # Full deployment
│   └── README.md                # Deployment guide
└── .github/
    └── workflows/
        └── deploy.yml           # CI/CD workflow

```

## 🛠️ Local Development

**Requirements**: Node.js 24+, .NET 9.0, Angular CLI 21

> **Note**: Open `task-tracker.code-workspace` for multi-project setup.

### Frontend

```bash
cd clients/task-tracker.web
npm install
npm start
```

Runs at `http://localhost:4200`

### Backend

```bash
cd backend/task-tracker.api
dotnet run
```

Runs at `http://localhost:5089` • Swagger: `http://localhost:5089/swagger`

## ☁️ Deployment

Deploy to Azure in one command:

```bash
cd deployment
./deploy-all.sh
```

See [deployment/README.md](deployment/README.md) for setup details.

## 🔧 Configuration

### Backend Configuration

Edit `backend/task-tracker.api/appsettings.json`:

```json
{
  "Cors": {
    "AllowedOrigins": [
      "http://localhost:4200",
      "https://your-frontend.azurewebsites.net"
    ]
  }
}
```

### Frontend Configuration

Edit `clients/task-tracker.web/src/environments/environment.ts`:

```typescript
export const environment = {
  production: true,
  apiUrl: 'https://your-backend.azurewebsites.net/tasks'
};
```

## 📊 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/tasks` | Get all tasks |
| GET | `/tasks/{id}` | Get task by ID |
| POST | `/tasks` | Create new task |
| PUT | `/tasks/{id}` | Update task |
| DELETE | `/tasks/{id}` | Delete task |
