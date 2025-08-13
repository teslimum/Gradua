# Gradua Smart Contract

A comprehensive academic graduation management system built on the Stacks blockchain using Clarity smart contract language.

## Overview

Gradua is a decentralized application that manages student enrollments, degree programs, and graduation certificates on the blockchain. It provides a transparent, immutable, and verifiable system for academic credential management.

## Features

- **Student Management**: Enroll and track students throughout their academic journey
- **Degree Programs**: Create and manage various degree programs and requirements
- **Graduation Certificates**: Issue verified graduation certificates with GPA and honors
- **Credential Verification**: Blockchain-based verification of academic achievements
- **Access Control**: Owner-only administrative functions with proper authorization
- **Data Integrity**: Immutable academic records stored on the blockchain

## Contract Architecture

### Data Structures

#### Students Map
```clarity
{ student-id: uint } -> {
  wallet: principal,
  name: (string-ascii 50),
  enrolled: bool,
  graduation-date: (optional uint),
  degree-id: (optional uint)
}
```

#### Degrees Map
```clarity
{ degree-id: uint } -> {
  name: (string-ascii 100),
  institution: (string-ascii 100),
  requirements-met: bool,
  issued-by: principal
}
```

#### Graduation Certificates Map
```clarity
{ student-id: uint, degree-id: uint } -> {
  graduation-date: uint,
  gpa: uint,
  honors: (optional (string-ascii 20)),
  verified: bool
}
```

## Functions

### Read-Only Functions

#### `get-contract-owner`
Returns the contract owner's principal address.

#### `get-student (student-id uint)`
Retrieves student information by student ID.
- **Parameters**: `student-id` - Unique student identifier
- **Returns**: Student data or `none`

#### `get-degree (degree-id uint)`
Retrieves degree program information by degree ID.
- **Parameters**: `degree-id` - Unique degree identifier
- **Returns**: Degree data or `none`

#### `get-student-by-wallet (wallet principal)`
Finds student information using their wallet address.
- **Parameters**: `wallet` - Student's wallet principal
- **Returns**: Student data or `none`

#### `get-graduation-certificate (student-id uint) (degree-id uint)`
Retrieves graduation certificate for a specific student and degree.
- **Parameters**: 
  - `student-id` - Student identifier
  - `degree-id` - Degree identifier
- **Returns**: Certificate data or `none`

#### `is-student-graduated (student-id uint)`
Checks if a student has graduated.
- **Parameters**: `student-id` - Student identifier
- **Returns**: `true` if graduated, `false` otherwise

### Public Functions

#### `enroll-student (name (string-ascii 50)) (wallet principal)`
Enrolls a new student in the system.
- **Access**: Owner only
- **Parameters**: 
  - `name` - Student's name (max 50 characters)
  - `wallet` - Student's wallet principal
- **Returns**: Student ID on success

#### `create-degree (name (string-ascii 100)) (institution (string-ascii 100))`
Creates a new degree program.
- **Access**: Owner only
- **Parameters**: 
  - `name` - Degree name (max 100 characters)
  - `institution` - Institution name (max 100 characters)
- **Returns**: Degree ID on success

#### `graduate-student (student-id uint) (degree-id uint) (gpa uint) (honors (optional (string-ascii 20)))`
Awards a degree to a student and creates a graduation certificate.
- **Access**: Owner only
- **Parameters**: 
  - `student-id` - Student identifier
  - `degree-id` - Degree identifier
  - `gpa` - Grade Point Average
  - `honors` - Optional honors designation (max 20 characters)
- **Returns**: Success confirmation

#### `verify-certificate (student-id uint) (degree-id uint)`
Verifies a graduation certificate.
- **Access**: Owner only
- **Parameters**: 
  - `student-id` - Student identifier
  - `degree-id` - Degree identifier
- **Returns**: Success confirmation

#### `update-degree-requirements (degree-id uint) (requirements-met bool)`
Updates the requirements status for a degree program.
- **Access**: Owner only
- **Parameters**: 
  - `degree-id` - Degree identifier
  - `requirements-met` - Whether requirements are met
- **Returns**: Success confirmation

## Error Codes

- `u100` - `ERR-OWNER-ONLY`: Action restricted to contract owner
- `u101` - `ERR-NOT-FOUND`: Requested entity not found
- `u102` - `ERR-ALREADY-EXISTS`: Entity already exists
- `u103` - `ERR-UNAUTHORIZED`: Unauthorized access attempt
- `u104` - `ERR-INVALID-DEGREE`: Invalid degree specification
- `u105` - `ERR-STUDENT-NOT-ENROLLED`: Student not enrolled in system

## Usage Examples

### Deploying the Contract

```bash
# Using Clarinet CLI
clarinet deploy gradua.clar
```

### Enrolling a Student

```clarity
(contract-call? .gradua enroll-student "John Doe" 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Creating a Degree Program

```clarity
(contract-call? .gradua create-degree "Bachelor of Science in Computer Science" "Tech University")
```

### Graduating a Student

```clarity
(contract-call? .gradua graduate-student u1 u1 u350 (some "Magna Cum Laude"))
```

### Verifying Student Information

```clarity
(contract-call? .gradua get-student u1)
```

## Security Considerations

1. **Access Control**: Administrative functions are restricted to the contract owner
2. **Data Validation**: Input validation prevents invalid data entry
3. **Duplicate Prevention**: Prevents duplicate student enrollments and graduations
4. **Immutable Records**: Once graduated, student records cannot be modified
5. **Verification System**: Built-in certificate verification mechanism

## Development Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart)

### Installation

1. Clone the repository
```bash
git clone <repository-url>
cd gradua-contract
```

2. Initialize Clarinet project
```bash
clarinet new gradua
```

3. Add the contract
```bash
cp gradua.clar contracts/
```

4. Test the contract
```bash
clarinet test
```

### Testing

Create comprehensive test cases covering:
- Student enrollment workflows
- Degree creation and management
- Graduation processes
- Error handling scenarios
- Access control validation

## Deployment

### Testnet Deployment

```bash
clarinet deploy --testnet
```

### Mainnet Deployment

```bash
clarinet deploy --mainnet
```

## API Integration

The contract can be integrated with web applications using:
- Stacks.js library for JavaScript applications
- Stacks API for REST-based interactions
- WebSocket connections for real-time updates

## Future Enhancements

- **Multi-signature Support**: Require multiple approvals for sensitive operations
- **Batch Operations**: Process multiple students simultaneously
- **Grade Transcripts**: Detailed course-by-course academic records
- **Transfer Credits**: Support for credit transfers between institutions
- **NFT Certificates**: Convert certificates to NFTs for enhanced portability
- **Automated Verification**: Integration with external verification systems

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add comprehensive tests
5. Submit a pull request