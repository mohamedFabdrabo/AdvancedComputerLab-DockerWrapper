param(
    [string]$MongoHost = "acl_mongodb",
    [string]$MongoPort = "27017",
    [string]$MongoUser = "root",
    [string]$MongoPassword = "password",
    [string]$MongoDb = "advancedcomputerlab"
)

$ErrorActionPreference = "Stop"

Write-Host "=========================================="
Write-Host "ACL Database Seeding Script (PowerShell)"
Write-Host "=========================================="
Write-Host ""

# FIXED: build Mongo URL safely
# $MongoUrl = "mongodb://{0}:{1}@{2}:{3}/{4}?authSource=admin" -f `
#     $MongoUser,
#     $MongoPassword,
#     $MongoHost,
#     $MongoPort,
#     $MongoDb

$MongoUrl = "mongodb://root:password@acl_mongodb:27017/advancedcomputerlab?authSource=admin"

Write-Host "Connecting to MongoDB at: $MongoHost`:$MongoPort"
Write-Host "Database: $MongoDb"
Write-Host ""

Write-Host "Waiting for MongoDB to be ready..."

$maxAttempts = 30
$attempt = 0

while ($attempt -lt $maxAttempts) {
    try {
        $result = & mongosh $MongoUrl --eval "db.adminCommand('ping')" 2>&1

        if ($result -match "ok") {
            Write-Host "MongoDB is ready"
            break
        }
    }
    catch {
    }

    $attempt++

    if ($attempt -eq $maxAttempts) {
        Write-Host "MongoDB connection failed after $maxAttempts attempts"
        exit 1
    }

    Write-Host "Attempt $attempt/$maxAttempts"
    Start-Sleep -Seconds 1
}

Write-Host ""
Write-Host "Starting data seeding..."
Write-Host ""

$seedScript = @"
// Use the correct database
db = db.getSiblingDB('advancedcomputerlab');

db.counters.deleteMany({});
db.counters.insertMany([
    { name: "rid", seq: 0 },
    { name: "sid", seq: 0 },
    { name: "hr", seq: 0 },
    { name: "ac", seq: 0 },
    { name: "cid", seq: 0 }
]);

db.locations.deleteMany({});
const locations = db.locations.insertMany([
    {
        name: "Lab A201",
        type: "lab",
        capacity: 30,
        occupation: "available"
    },
    {
        name: "Lecture Hall C101",
        type: "hall",
        capacity: 100,
        occupation: "available"
    },
    {
        name: "Tutorial Room B302",
        type: "tutorial",
        capacity: 20,
        occupation: "available"
    },
    {
        name: "Office A105",
        type: "office",
        capacity: 2,
        occupation: "available"
    }
]);

const locationIds = locations.insertedIds;

db.departments.deleteMany({});
db.departments.insertOne({
    name: "Computer Science",
    HOD: "hr-0"
});

const bcrypt = require('bcryptjs');
const salt = bcrypt.genSaltSync(10);
const hashedPassword = bcrypt.hashSync("123456", salt);

db.hrmembers.deleteMany({});
db.hrmembers.insertMany([
    {
        name: "Ahmed Hassan",
        email: "ahmed.hassan@hr.edu.eg",
        password: hashedPassword,
        role: "HR",
        gender: "Male",
        salary: 15000,
        officeLocation: locationIds[3],
        dayoff: "Friday",
        member_id: "hr-0",
        attendanceRecord: [],
        ccid: null,
        createdAt: new Date()
    }
]);

db.academicmembers.deleteMany({});
db.academicmembers.insertMany([
    {
        name: "Dr. Mohamed Karim",
        email: "m.karim@cs.edu.eg",
        password: hashedPassword,
        role: "HOD",
        gender: "Male",
        salary: 25000,
        officeLocation: locationIds[3],
        dayoff: "Friday",
        member_id: "ac-0",
        department: "Computer Science",
        attendanceRecord: [],
        createdAt: new Date()
    }
]);

db.departments.updateOne(
    { name: "Computer Science" },
    { `$set: { HOD: "ac-0" } }
);

print("Seeding completed successfully");
"@

$tempScriptPath = [System.IO.Path]::ChangeExtension(
    [System.IO.Path]::GetTempFileName(),
    ".js"
)

Set-Content -Path $tempScriptPath -Value $seedScript -Encoding UTF8

try {
    & mongosh $MongoUrl $tempScriptPath

    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "Seeding completed successfully"
        Write-Host ""
        Write-Host "Test login:"
        Write-Host "Email: m.karim@cs.edu.eg"
        Write-Host "Password: 123456"
    }
    else {
        Write-Host "Seeding failed"
        exit 1
    }
}
finally {
    Remove-Item $tempScriptPath -Force -ErrorAction SilentlyContinue
}