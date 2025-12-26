# Task Tracker

A modern task management application built with Angular and ASP.NET Core, featuring a beautiful UI and seamless deployment to Azure.

## 🏗️ Architecture

- **Frontend**: Angular 21 with Material Design
- **Backend**: ASP.NET Core 9.0 Web API
- **Deployment**: Azure App Services with automated CI/CD

## 🚀 Features

- ✅ Create, update, and delete tasks
- 📝 Task status management (To Do, In Progress, Done)
- 🎨 Modern, responsive UI with Material Design
- 🌙 Dark mode support
- 📱 Mobile-friendly
- 🔄 Real-time updates
- 🎯 Interactive onboarding tour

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

### Prerequisites

- .NET 9.0 SDK
- Node.js 20+ and npm
- Azure CLI (for deployment)

### Backend Setup

```bash
cd backend/task-tracker.api
dotnet restore
dotnet run
```

Backend API will be available at `http://localhost:5089`
Swagger UI: `http://localhost:5089/swagger`

### Frontend Setup

```bash
cd clients/task-tracker.web
npm install
npm start
```

Frontend will be available at `http://localhost:4200`

## ☁️ Azure Deployment

This project includes complete Azure deployment automation using shell scripts and GitHub Actions.

### Quick Deploy

1. **Setup Azure infrastructure** (one-time):
   ```bash
   cd deployment
   cp .env.example .env
   # Edit .env with your values
   ./azure-setup.sh
   ```

2. **Deploy applications**:
   ```bash
   ./deploy-all.sh
   ```

3. **Enable CI/CD** (optional):
   - Configure GitHub secrets (see [deployment/README.md](deployment/README.md))
   - Push to main branch or merge PR to trigger automatic deployment

### Deployment Features

- ✅ **Hybrid Approach**: Shell scripts work locally AND in GitHub Actions
- ✅ **One-Command Setup**: Create all Azure resources automatically
- ✅ **Automated CI/CD**: Deploy on PR merge to main
- ✅ **Cost Optimized**: Shared App Service Plan for both apps
- ✅ **Production Ready**: HTTPS, CORS, and security headers configured

For detailed deployment instructions, see [deployment/README.md](deployment/README.md).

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

## 🎨 UI Components

- **Home Component**: Main task list view with add/edit functionality
- **Toolbar Component**: App header with theme toggle
- **Tour Overlay**: Interactive onboarding guide
- **Welcome Dialog**: First-time user greeting

## 🔐 Security Features

- HTTPS enforcement
- CORS configuration
- Secure cookie handling
- XSS protection headers
- Content security policy

## 💾 Data Storage

Currently uses **in-memory storage** for simplicity. Data is lost on app restart.

**Future Enhancement**: Add database support
- Azure Cosmos DB (NoSQL)
- Azure SQL Database (Relational)
- PostgreSQL

## 📈 Monitoring

View application logs:

```bash
# Backend logs
az webapp log tail --name YOUR-BACKEND-APP --resource-group YOUR-RESOURCE-GROUP

# Frontend logs
az webapp log tail --name YOUR-FRONTEND-APP --resource-group YOUR-RESOURCE-GROUP
```

## 💰 Cost Estimate

Running on Azure App Service:

- **Free Tier (F1)**: $0/month (limited resources, good for testing)
- **Basic Tier (B1)**: ~$13/month (recommended for production)
- Both apps share the same App Service Plan

See [deployment/README.md](deployment/README.md) for cost optimization tips.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Commit your changes: `git commit -am 'Add my feature'`
4. Push to the branch: `git push origin feature/my-feature`
5. Submit a Pull Request

## 📝 License

This project is open source and available under the MIT License.

## 🆘 Support

- **Deployment Issues**: See [deployment/README.md](deployment/README.md)
- **GitHub Actions**: See [.github/workflows/README.md](.github/workflows/README.md)
- **Azure Documentation**: [App Service Docs](https://docs.microsoft.com/azure/app-service)

## 🎯 Roadmap

- [ ] Add database persistence (Cosmos DB or SQL)
- [ ] Implement user authentication
- [ ] Add task categories and tags
- [ ] Task search and filtering
- [ ] Due dates and reminders
- [ ] Task sharing and collaboration
- [ ] Mobile app (Flutter)

## 🙏 Acknowledgments

- Built with Angular and ASP.NET Core
- UI powered by Angular Material
- Deployed on Azure App Services
- CI/CD with GitHub Actions
