// Initialize counters
db.counters.deleteMany({});
db.counters.insertMany([
  { name: "rid", seq: 0 },
  { name: "sid", seq: 0 },
  { name: "hr", seq: 0 },
  { name: "ac", seq: 0 },
  { name: "cid", seq: 0 }
]);
print("✓ Counters created");

// Get location IDs for reference
const locationIds = [];
db.locations.deleteMany({});
const locResult = db.locations.insertMany([
  { name: "Lab A201", type: "lab", capacity: 30, occupation: "available" },
  { name: "Lecture Hall C101", type: "hall", capacity: 100, occupation: "available" },
  { name: "Tutorial Room B302", type: "tutorial", capacity: 20, occupation: "available" },
  { name: "Office A105", type: "office", capacity: 2, occupation: "available" }
]);
// Convert to array
Object.keys(locResult.insertedIds).forEach(key => locationIds.push(locResult.insertedIds[key]));
print("✓ Locations created");

// Create department
db.departments.deleteMany({});
db.departments.insertOne({ name: "Computer Science", HOD: "hr-0" });
print("✓ Department created");

// Create HR members with plaintext password for TEST ONLY
// Note: In production, passwords MUST be hashed using bcryptjs or similar
db.hrmembers.deleteMany({});
db.hrmembers.insertMany([
  { name: "Ahmed Hassan", email: "ahmed.hassan@hr.edu.eg", password: "123456", role: "HR", gender: "Male", salary: 15000, officeLocation: locationIds[3], dayoff: "Friday", member_id: "hr-0", attendanceRecord: [], ccid: null, createdAt: new Date() },
  { name: "Fatima Ali", email: "fatima.ali@hr.edu.eg", password: "123456", role: "HR", gender: "Female", salary: 14000, officeLocation: locationIds[3], dayoff: "Saturday", member_id: "hr-1", attendanceRecord: [], ccid: null, createdAt: new Date() }
]);
print("✓ HR Members created");
print("  Email: ahmed.hassan@hr.edu.eg | Password: 123456");
print("  Email: fatima.ali@hr.edu.eg | Password: 123456");

// Create academic members
db.academicmembers.deleteMany({});
const acResult = db.academicmembers.insertMany([
  { name: "Dr. Mohamed Karim", email: "m.karim@cs.edu.eg", password: "123456", role: "HOD", gender: "Male", salary: 25000, officeLocation: locationIds[3], dayoff: "Friday", member_id: "ac-0", department: "Computer Science", attendanceRecord: [], createdAt: new Date() },
  { name: "Dr. Sarah Ibrahim", email: "s.ibrahim@cs.edu.eg", password: "123456", role: "Course Instructor", gender: "Female", salary: 18000, officeLocation: locationIds[3], dayoff: "Saturday", member_id: "ac-1", department: "Computer Science", attendanceRecord: [], createdAt: new Date() },
  { name: "Eng. Omar Mansour", email: "o.mansour@cs.edu.eg", password: "123456", role: "Course Instructor", gender: "Male", salary: 17000, officeLocation: locationIds[3], dayoff: "Sunday", member_id: "ac-2", department: "Computer Science", attendanceRecord: [], createdAt: new Date() },
  { name: "Prof. Layla Hassan", email: "l.hassan@cs.edu.eg", password: "123456", role: "Course Instructor", gender: "Female", salary: 22000, officeLocation: locationIds[3], dayoff: "Monday", member_id: "ac-3", department: "Computer Science", attendanceRecord: [], createdAt: new Date() }
]);

// Update department HOD
db.departments.updateOne({ name: "Computer Science" }, { $set: { HOD: "ac-0" } });

print("✓ Academic Members created");
print("  Email: m.karim@cs.edu.eg (HOD) | Password: 123456");
print("  Email: s.ibrahim@cs.edu.eg (Course Instructor) | Password: 123456");
print("  Email: o.mansour@cs.edu.eg (Course Instructor) | Password: 123456");
print("  Email: l.hassan@cs.edu.eg (Course Instructor) | Password: 123456");

// Create courses
const acIds = acResult.insertedIds;
db.courses.deleteMany({});
db.courses.insertMany([
  { courseID: "CSEN701", name: "Advanced Algorithms", credits: 3, department: "Computer Science", onlineLink: "https://zoom.us/j/123456789", instructors: [acIds[1], acIds[2]], slots: [], courseCoordinator: acIds[1], createdAt: new Date() },
  { courseID: "CSEN702", name: "Database Systems", credits: 4, department: "Computer Science", onlineLink: "https://zoom.us/j/987654321", instructors: [acIds[2], acIds[3]], slots: [], courseCoordinator: acIds[2], createdAt: new Date() },
  { courseID: "CSEN703", name: "Machine Learning", credits: 3, department: "Computer Science", onlineLink: "https://zoom.us/j/555666777", instructors: [acIds[3]], slots: [], courseCoordinator: acIds[3], createdAt: new Date() }
]);
print("✓ Courses created");

// Create slots
db.slots.deleteMany({});
db.slots.insertMany([
  { slotID: "SLOT-001", courseID: "CSEN701", type: "lecture", day: "Sunday", time: "10:00 - 11:30", location: locationIds[1], instructor: acIds[1], students: [], createdAt: new Date() },
  { slotID: "SLOT-002", courseID: "CSEN701", type: "tutorial", day: "Monday", time: "14:00 - 15:30", location: locationIds[2], instructor: acIds[2], students: [], createdAt: new Date() },
  { slotID: "SLOT-003", courseID: "CSEN702", type: "lecture", day: "Tuesday", time: "10:00 - 11:30", location: locationIds[1], instructor: acIds[2], students: [], createdAt: new Date() },
  { slotID: "SLOT-004", courseID: "CSEN703", type: "lab", day: "Wednesday", time: "16:00 - 18:00", location: locationIds[0], instructor: acIds[3], students: [], createdAt: new Date() }
]);
print("✓ Course slots created");

// Create leave requests
db.requests.deleteMany({});
db.requests.insertMany([
  {
    rid: 1,
    sender: acIds[1],
    receiver: [acIds[0]],
    senderComment: "Requesting leave for conference attendance",
    type: "Annual",
    state: "Pending",
    day: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000),
    createdAt: new Date()
  },
  {
    rid: 2,
    sender: acIds[2],
    receiver: [acIds[0]],
    senderComment: "Compensation leave for weekend work",
    type: "Compensation",
    state: "Pending",
    day: new Date(Date.now() + 3 * 24 * 60 * 60 * 1000),
    reason: "Taught extra session on Friday",
    createdAt: new Date()
  }
]);
print("✓ Leave requests created");

// Create attendance records
db.attendancerecords.deleteMany({});
db.attendancerecords.insertMany([
  { member: acIds[1], date: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000), signInTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 8 * 60 * 60 * 1000), signOutTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 16 * 60 * 60 * 1000), status: "Present" },
  { member: acIds[2], date: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000), signInTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 9 * 60 * 60 * 1000), signOutTime: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000 + 17 * 60 * 60 * 1000), status: "Present" }
]);
print("✓ Attendance records created");

print("\n========================================");
print("✓ DATABASE SEEDING COMPLETED SUCCESSFULLY!");
print("========================================");
print("\nYou can now login at http://localhost:3000");
print("All test accounts use password: 123456\n");
