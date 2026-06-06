# Start Production Intelligence Platform on Windows

## Step 1: Setup Database in MySQL Workbench

1. **Open MySQL Workbench**
2. **Connect to your MySQL server** (root user with password: `Root@1234`)
3. **Open the SQL script**: `setup-database.sql`
4. **Execute the script** (Click the lightning bolt icon or press Ctrl+Shift+Enter)
5. **Verify success** - You should see confirmation messages

## Step 2: Start the Backend

Open PowerShell in the project directory and run:

```powershell
cd backend
mvn spring-boot:run
```

**Wait for the message**: `Started ProductionIntelligenceApplication`

The backend will be available at: **http://localhost:8080**

## Step 3: Test the Backend

Open your browser and go to:
- **Health Check**: http://localhost:8080/actuator/health
- **API Base**: http://localhost:8080/api/v1

## Step 4: Login

Use the default credentials:
- **Username**: `admin`
- **Password**: `Admin@123`

## API Endpoints

### Authentication
```
POST http://localhost:8080/api/v1/auth/login
Content-Type: application/json

{
  "username": "admin",
  "password": "Admin@123"
}
```

### Get Incidents
```
GET http://localhost:8080/api/v1/incidents
Authorization: Bearer <your-token>
```

### Check Deployment Safety
```
GET http://localhost:8080/api/v1/deployment/safety/my-service
Authorization: Bearer <your-token>
```

## Troubleshooting

### Backend won't start
- Check if MySQL is running (Services → MySQL80)
- Verify database was created: Open MySQL Workbench → Check for `pip_db` database
- Check logs in the console for errors

### Port 8080 already in use
Edit `.env` file and change:
```
SERVER_PORT=8081
```

### Database connection error
Verify in `.env` file:
```
DB_HOST=localhost
DB_PORT=3306
DB_USERNAME=pip_user
DB_PASSWORD=SecurePipPassword123!
```

## What Gets Created

The application will automatically:
1. ✅ Create all database tables (users, incidents, metrics, alerts, reports)
2. ✅ Create indexes for performance
3. ✅ Insert default admin user
4. ✅ Start the incident detection engine (runs every 2 minutes)
5. ✅ Enable all REST APIs

## Stopping the Application

Press `Ctrl+C` in the PowerShell window where the backend is running.

## Note About Frontend

The frontend requires Node.js. If you want to run the full UI:

1. Install Node.js from: https://nodejs.org/ (LTS version)
2. Then run:
```powershell
cd frontend
npm install
npm run dev
```

Frontend will be available at: http://localhost:5173

For now, you can test the backend APIs using:
- **Postman**: https://www.postman.com/downloads/
- **Thunder Client** (VS Code extension)
- **curl** commands in PowerShell
- Browser for GET requests
