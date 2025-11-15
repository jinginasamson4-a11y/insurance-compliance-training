# Insurance Compliance Training

Smart contract system for managing insurance compliance education and certification. This platform handles course management, student enrollment, quiz tracking, regulatory updates, and certification issuance with expiry management.

## Platform Features

- **Course Management**: Create courses with customizable passing scores and credit hours
- **Student Enrollment**: Track student enrollment and progress through courses
- **Assessment Tracking**: Record quiz results and automatic pass/fail determination
- **Certification Management**: Issue time-limited certifications with renewal tracking
- **Regulatory Updates**: Publish compliance updates tied to specific courses
- **Audit Trail**: Immutable records of all certifications and completions

## Course Categories

Supported compliance areas:
- Regulatory updates and rule changes
- Ethics and conduct requirements  
- Continuing education credits
- Professional certifications

## Certification Model

- Certificates issued upon passing course exams
- Configurable expiry periods (tracked in years)
- Renewal flags for tracking recertification needs
- Credit hour accumulation per completion
- Automatic certification date recording

## Public Functions

- `create-course` - Setup new compliance course with pass requirements
- `enroll-student` - Register student in course
- `record-quiz-result` - Log assessment score and determine pass status
- `issue-certification` - Award certificate upon passing
- `publish-regulatory-update` - Share compliance changes with enrolled students

## Read-Only Functions

- `get-course` - Retrieve course details
- `get-enrollment` - Check student progress
- `get-certification` - Verify certification status
- `get-total-certified` - Query total certified professionals
