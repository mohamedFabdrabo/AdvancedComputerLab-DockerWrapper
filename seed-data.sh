#!/bin/bash

# Advanced Computer Lab - MongoDB Seed Data Script
# Creates test accounts and demo data for development/testing
# Run this after docker-compose is running

set -e

echo "=========================================="
echo "ACL Database Seeding Script"
echo "=========================================="
echo ""

# MongoDB connection details
MONGO_HOST="localhost"
MONGO_PORT="27017"
MONGO_USER="root"
MONGO_PASSWORD="password"
MONGO_DB="advancedcomputerlab"
MONGO_URL="mongodb://${MONGO_USER}:${MONGO_PASSWORD}@${MONGO_HOST}:${MONGO_PORT}/${MONGO_DB}?authSource=admin"

echo "Connecting to MongoDB at: ${MONGO_HOST}:${MONGO_PORT}"
echo "Database: ${MONGO_DB}"
echo ""

# Wait for MongoDB to be ready
echo "Waiting for MongoDB to be ready..."
for i in {1..30}; do
    if mongosh "${MONGO_URL}" --eval "db.adminCommand('ping')" &>/dev/null; then
        echo "✓ MongoDB is ready"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "✗ MongoDB connection failed after 30 attempts"
        exit 1
    fi
    echo "  Attempt $i/30..."
    sleep 1
done

echo ""
echo "Starting data seeding..."
echo ""

# Create seed data using mongosh
mongosh "${MONGO_URL}" << 'MONGO_SCRIPT'

// Use the correct database
db = db.getSiblingDB('advancedcomputerlab');

console.log("=== Initializing Counters ===");
db.counters.deleteMany({});
db.counters.insertMany([
  { name: "rid", seq: 0 },
  { name: "sid", seq: 0 },
  { name: "hr", seq: 0 },
  { name: "ac", seq: 0 },
  { name: "cid", seq: 0 }
]);
console.log("✓ Counters initialized");

console.log("\n=== Creating Test Locations ===");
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
console.log(`✓ Created ${locations.insertedIds.length} locations`);

console.log("\n=== Creating Test Department ===");
db.departments.deleteMany({});
const deptResult = db.departments.insertOne({
  name: "Computer Science",
  HOD: "hr-0"  // Will be updated after creating HR
});
const deptId = deptResult.insertedId;
console.log("✓ Department created");

console.log("\n=== Creating Test HR Members ===");
// Use bcrypt to hash password "123456"
// Hash: $2a$10$qJ.WfKN3T.9R8mW5l.W.k.KJ1N9kJ3K9L0M1N2O3P4Q5R6S7T8U9V0
const bcrypt = require('bcryptjs');
const salt = bcrypt.genSaltSync(10);
const hashedPassword = bcrypt.hashSync("123456", salt);

db.hrmembers.deleteMany({});
const hrMembers = db.hrmembers.insertMany([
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
  },
  {
    name: "Fatima Ali",
    email: "fatima.ali@hr.edu.eg",
    password: hashedPassword,
    role: "HR",
    gender: "Female",
    salary: 14000,
    officeLocation: locationIds[3],
    dayoff: "Saturday",
    member_id: "hr-1",
    attendanceRecord: [],
    ccid: null,
    createdAt: new Date()
  }
]);
const hrIds = hrMembers.insertedIds;
console.log(`✓ Created ${hrMembers.insertedIds.length} HR members`);
console.log(`  - Email: ahmed.hassan@hr.edu.eg (Password: 123456)`);
console.log(`  - Email: fatima.ali@hr.edu.eg (Password: 123456)`);

console.log("\n=== Creating Test Academic Members ===");
db.academicmembers.deleteMany({});
const academicMembers = db.academicmembers.insertMany([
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
  },
  {
    name: "Dr. Sarah Ibrahim",
    email: "s.ibrahim@cs.edu.eg",
    password: hashedPassword,
    role: "Instructor",
    gender: "Female",
    salary: 18000,
    officeLocation: locationIds[3],
    dayoff: "Saturday",
    member_id: "ac-1",
    department: "Computer Science",
    attendanceRecord: [],
    createdAt: new Date()
  },
  {
    name: "Eng. Omar Mansour",
    email: "o.mansour@cs.edu.eg",
    password: hashedPassword,
    role: "Instructor",
    gender: "Male",
    salary: 17000,
    officeLocation: locationIds[3],
    dayoff: "Sunday",
    member_id: "ac-2",
    department: "Computer Science",
    attendanceRecord: [],
    createdAt: new Date()
  },
  {
    name: "Prof. Layla Hassan",
    email: "l.hassan@cs.edu.eg",
    password: hashedPassword,
    role: "Instructor",
    gender: "Female",
    salary: 22000,
    officeLocation: locationIds[3],
    dayoff: "Monday",
    member_id: "ac-3",
    department: "Computer Science",
    attendanceRecord: [],
    createdAt: new Date()
  }
]);
const academicIds = academicMembers.insertedIds;
console.log(`✓ Created ${academicMembers.insertedIds.length} academic members`);
console.log(`  - Email: m.karim@cs.edu.eg (Role: HOD, Password: 123456)`);
console.log(`  - Email: s.ibrahim@cs.edu.eg (Role: Instructor, Password: 123456)`);
console.log(`  - Email: o.mansour@cs.edu.eg (Role: Instructor, Password: 123456)`);
console.log(`  - Email: l.hassan@cs.edu.eg (Role: Instructor, Password: 123456)`);

// Update department HOD
db.departments.updateOne(
  { name: "Computer Science" },
  { $set: { HOD: "ac-0" } }
);

console.log("\n=== Creating Test Courses ===");
db.courses.deleteMany({});
const courses = db.courses.insertMany([
  {
    courseID: "CSEN701",
    name: "Advanced Algorithms",
    credits: 3,
    department: "Computer Science",
    onlineLink: "https://zoom.us/j/123456789",
    instructors: [academicIds[1], academicIds[2]],
    slots: [],
    courseCoordinator: academicIds[1],
    createdAt: new Date()
  },
  {
    courseID: "CSEN702",
    name: "Database Systems",
    credits: 4,
    department: "Computer Science",
    onlineLink: "https://zoom.us/j/987654321",
    instructors: [academicIds[2], academicIds[3]],
    slots: [],
    courseCoordinator: academicIds[2],
    createdAt: new Date()
  },
  {
    courseID: "CSEN703",
    name: "Machine Learning",
    credits: 3,
    department: "Computer Science",
    onlineLink: "https://zoom.us/j/555666777",
    instructors: [academicIds[3]],
    slots: [],
    courseCoordinator: academicIds[3],
    createdAt: new Date()
  }
]);
console.log(`✓ Created ${courses.insertedIds.length} courses`);

console.log("\n=== Creating Test Slots ===");
db.slots.deleteMany({});
const slots = db.slots.insertMany([
  {
    slotID: "SLOT-001",
    courseID: "CSEN701",
    type: "lecture",
    day: "Sunday",
    time: "10:00 - 11:30",
    location: locationIds[1],
    instructor: academicIds[1],
    students: [],
    createdAt: new Date()
  },
  {
    slotID: "SLOT-002",
    courseID: "CSEN701",
    type: "tutorial",
    day: "Monday",
    time: "14:00 - 15:30",
    location: locationIds[2],
    instructor: academicIds[2],
    students: [],
    createdAt: new Date()
  },
  {
    slotID: "SLOT-003",
    courseID: "CSEN702",
    type: "lecture",
    day: "Tuesday",
    time: "10:00 - 11:30",
    location: locationIds[1],
    instructor: academicIds[2],
    students: [],
    createdAt: new Date()
  },
  {
    slotID: "SLOT-004",
    courseID: "CSEN703",
    type: "lab",
    day: "Wednesday",
    time: "16:00 - 18:00",
    location: locationIds[0],
    instructor: academicIds[3],
    students: [],
    createdAt: new Date()
  }
]);
console.log(`✓ Created ${slots.insertedIds.length} slots`);

console.log("\n=== Creating Test Requests ===");
db.requests.deleteMany({});
const requests = db.requests.insertMany([
  {
    rid: "REQ-001",
    sender: academicIds[1],
    receiver: [academicIds[0]],
    senderComment: "Requesting leave for conference attendance",
    type: "Annual",
    state: "Pending",
    day: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
    createdAt: new Date()
  },
  {
    rid: "REQ-002",
    sender: academicIds[2],
    receiver: [academicIds[0]],
    senderComment: "Compensation leave for weekend work",
    type: "Compensation",
    state: "Pending",
    day: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000),
    reason: "Taught extra session on Friday",
    createdAt: new Date()
  }
]);
console.log(`✓ Created ${requests.insertedIds.length} leave requests`);

console.log("\n=== Creating Test Attendance Records ===");
db.attendancerecords.deleteMany({});
const attendanceRecords = db.attendancerecords.insertMany([
  {
    member: academicIds[1],
    date: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000),
    signInTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 8 * 60 * 60 * 1000),
    signOutTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 16 * 60 * 60 * 1000),
    status: "Present"
  },
  {
    member: academicIds[2],
    date: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000),
    signInTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 9 * 60 * 60 * 1000),
    signOutTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 17 * 60 * 60 * 1000),
    status: "Present"
  }
]);
console.log(`✓ Created ${attendanceRecords.insertedIds.length} attendance records`);

console.log("\n========================================");
console.log("✓ Database seeding completed successfully!");
console.log("========================================\n");

console.log("TEST ACCOUNTS CREATED:");
console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
console.log("\n📌 HR MEMBERS:");
console.log("  1. Email: ahmed.hassan@hr.edu.eg");
console.log("     Role: HR Member");
console.log("     Password: 123456");
console.log("");
console.log("  2. Email: fatima.ali@hr.edu.eg");
console.log("     Role: HR Member");
console.log("     Password: 123456");

console.log("\n📌 ACADEMIC MEMBERS:");
console.log("  1. Email: m.karim@cs.edu.eg");
console.log("     Role: HOD (Head of Department)");
console.log("     Password: 123456");
console.log("");
console.log("  2. Email: s.ibrahim@cs.edu.eg");
console.log("     Role: Instructor");
console.log("     Password: 123456");
console.log("");
console.log("  3. Email: o.mansour@cs.edu.eg");
console.log("     Role: Instructor");
console.log("     Password: 123456");
console.log("");
console.log("  4. Email: l.hassan@cs.edu.eg");
console.log("     Role: Instructor");
console.log("     Password: 123456");

console.log("\n📌 DEMO DATA CREATED:");
console.log("  ✓ 4 Test Locations (Labs, Halls, Offices)");
console.log("  ✓ 1 Computer Science Department");
console.log("  ✓ 3 Test Courses");
console.log("  ✓ 4 Course Slots");
console.log("  ✓ 2 Leave Requests");
console.log("  ✓ 2 Attendance Records");

console.log("\n🚀 Ready to login and explore the system!");
console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");

MONGO_SCRIPT

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Seeding completed successfully!"
    echo ""
    echo "Next steps:"
    echo "1. Open http://localhost:3000 in your browser"
    echo "2. Login with any of the test accounts above"
    echo "3. Default password for all accounts: 123456"
    echo ""
else
    echo ""
    echo "✗ Seeding failed!"
    exit 1
fi
