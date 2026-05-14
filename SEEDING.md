# Database Seeding Guide

This directory contains scripts to populate the MongoDB database with test accounts and demo data for the Advanced Computer Lab system.

## Overview

The seeding scripts create:

### Test Accounts (2 HR Members)
- **Ahmed Hassan** (ahmed.hassan@hr.edu.eg) - HR Member
- **Fatima Ali** (fatima.ali@hr.edu.eg) - HR Member

### Test Accounts (4 Academic Members)
- **Dr. Mohamed Karim** (m.karim@cs.edu.eg) - Head of Department (HOD)
- **Dr. Sarah Ibrahim** (s.ibrahim@cs.edu.eg) - Instructor
- **Eng. Omar Mansour** (o.mansour@cs.edu.eg) - Instructor
- **Prof. Layla Hassan** (l.hassan@cs.edu.eg) - Instructor

### Default Password for All Accounts
```
123456
```

### Demo Data Created
- ✓ 4 Test Locations (Labs, Lecture Halls, Tutorial Rooms, Offices)
- ✓ 1 Computer Science Department
- ✓ 3 Test Courses (Advanced Algorithms, Database Systems, Machine Learning)
- ✓ 4 Course Slots (Lectures, Tutorials, Labs)
- ✓ 2 Leave Requests (for testing approval workflows)
- ✓ 2 Attendance Records (for testing attendance tracking)

---

## Prerequisites

Before running the seed scripts, ensure:

1. **Docker is running** and containers are up:
   ```powershell
   cd AdvancedComputerLab-Docker
   docker-compose up -d
   ```

2. **MongoDB is healthy**:
   ```powershell
   docker-compose ps
   # Should show acl_mongodb with status "Healthy"
   ```

3. **mongosh is installed** on your system:
   ```powershell
   mongosh --version
   ```
   
   If not installed, download from: https://www.mongodb.com/try/download/shell

---

## Usage on Windows

### Option 1: Using PowerShell Script (Recommended for Windows)

```powershell
# Navigate to the Docker directory
cd e:\Development Directory\AdvancedComputerLab-Docker

# Run the PowerShell seed script
.\seed-data.ps1
```

**Advanced Options:**
```powershell
# Custom MongoDB host/port
.\seed-data.ps1 -MongoHost "192.168.1.100" -MongoPort "27017"

# Custom credentials
.\seed-data.ps1 -MongoUser "root" -MongoPassword "mypassword"
```

### Option 2: Using WSL/Git Bash

If you have WSL or Git Bash installed:

```bash
cd /mnt/e/Development\ Directory/AdvancedComputerLab-Docker
chmod +x seed-data.sh
./seed-data.sh
```

### Option 3: Manual MongoDB Connection

```powershell
# Connect directly to MongoDB
mongosh "mongodb://root:password@localhost:27017/advancedcomputerlab?authSource=admin"

# Then run the JavaScript commands from seed-data.sh
```

---

## Troubleshooting

### Issue: "mongosh: The term 'mongosh' is not recognized"

**Solution:** MongoDB Shell is not installed or not in PATH.
- Download from: https://www.mongodb.com/try/download/shell
- Add it to Windows PATH, or use full path:
  ```powershell
  C:\Program Files\MongoDB\mongosh.exe
  ```

### Issue: "Error: connect ECONNREFUSED 127.0.0.1:27017"

**Solution:** MongoDB container is not running.
```powershell
cd AdvancedComputerLab-Docker
docker-compose up -d
docker-compose logs mongodb  # Check for errors
```

### Issue: "Error: Authentication failed"

**Solution:** Wrong credentials. Verify your MongoDB password in `.env`:
```
MONGO_USER=root
MONGO_PASSWORD=password
```

### Issue: "Permission denied" on PowerShell script

**Solution:** Change execution policy temporarily:
```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
.\seed-data.ps1
```

---

## Verifying Seeded Data

After running the script, verify data was created:

```powershell
# Connect to MongoDB
mongosh "mongodb://root:password@localhost:27017/advancedcomputerlab?authSource=admin"

# Check collections
db.hrmembers.countDocuments()           # Should return 2
db.academicmembers.countDocuments()     # Should return 4
db.locations.countDocuments()            # Should return 4
db.departments.countDocuments()          # Should return 1
db.courses.countDocuments()              # Should return 3
db.slots.countDocuments()                # Should return 4
db.requests.countDocuments()             # Should return 2
db.attendancerecords.countDocuments()    # Should return 2

# List all HR members
db.hrmembers.find({}, { name: 1, email: 1, role: 1 })

# Exit
exit
```

---

## Testing Login

1. **Start the application** (if not running):
   ```powershell
   cd AdvancedComputerLab-Docker
   docker-compose up -d
   ```

2. **Open the web app**:
   - Frontend: http://localhost:3000
   - Backend API: http://localhost:5000

3. **Login with any test account**:
   - Email: `m.karim@cs.edu.eg` (or any other test email)
   - Password: `123456`

---

## Resetting Data

To clear all data and start fresh:

```powershell
mongosh "mongodb://root:password@localhost:27017/advancedcomputerlab?authSource=admin" << 'EOF'
db.dropDatabase()
EOF

# Then run the seed script again
.\seed-data.ps1
```

Or using direct command:
```powershell
docker-compose exec mongodb mongosh -u root -p password --eval "db.dropDatabase()" --authenticationDatabase admin advancedcomputerlab
```

---

## Script Details

### seed-data.ps1 (PowerShell)
- Windows-native version
- Uses PowerShell for execution
- Includes error handling and progress indication
- Recommended for Windows users

### seed-data.sh (Bash)
- Linux/Unix/WSL compatible
- Original bash implementation
- Use with WSL or Git Bash on Windows
- More portable across systems

Both scripts create identical data structures and test accounts.

---

## Security Notes

⚠️ **IMPORTANT**: These test accounts and default passwords are for **development/testing only**.

For production use:
1. Change all passwords immediately
2. Remove test accounts
3. Create proper user management endpoints
4. Implement role-based access control (RBAC)
5. Use environment variables for sensitive data
6. Enable MongoDB authentication in production

---

## FAQ

**Q: Can I modify the test data before seeding?**

A: Yes! Edit the seed script (`seed-data.ps1` or `seed-data.sh`), modify the data structure, and re-run.

**Q: How do I add more test accounts?**

A: Edit the script and add entries to the `db.hrmembers.insertMany()` or `db.academicmembers.insertMany()` arrays, then run again.

**Q: What if I want to keep existing data?**

A: The scripts delete collections before seeding. Comment out the `.deleteMany({})` lines to preserve existing data.

**Q: Can I seed from a different machine?**

A: Yes, change the `MongoHost` parameter:
```powershell
.\seed-data.ps1 -MongoHost "192.168.1.100"
```

---

## Support

For issues or questions:
1. Check the **Troubleshooting** section above
2. Review Docker Compose logs: `docker-compose logs`
3. Check MongoDB logs: `docker-compose logs mongodb`
4. Verify all containers are running: `docker-compose ps`

---

**Last Updated:** May 9, 2026  
**Version:** 1.0  
**Compatibility:** Windows, Linux, macOS with Docker & mongosh
