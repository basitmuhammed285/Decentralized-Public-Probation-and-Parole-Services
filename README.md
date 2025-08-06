# Decentralized Public Probation and Parole Services

A blockchain-based system for managing probation and parole services, providing transparency, accountability, and efficient coordination of supervision activities.

## System Overview

This system consists of five interconnected smart contracts that manage different aspects of probation and parole supervision:

### 1. Offender Supervision Scheduling Contract (`supervision-scheduling.clar`)
- Coordinates check-ins and monitoring appointments
- Tracks compliance with scheduled meetings
- Manages probation officer assignments
- Records attendance and violations

### 2. Electronic Monitoring Management Contract (`electronic-monitoring.clar`)
- Tracks ankle bracelets and GPS monitoring devices
- Records location data and violations
- Manages device assignments and battery status
- Alerts for tampering or zone violations

### 3. Community Service Coordination Contract (`community-service.clar`)
- Manages court-ordered community service assignments
- Tracks hours completed and remaining
- Coordinates with approved service organizations
- Records completion certificates

### 4. Substance Abuse Testing Contract (`substance-testing.clar`)
- Coordinates drug and alcohol testing schedules
- Records test results and compliance
- Manages testing facility assignments
- Tracks violation patterns

### 5. Reentry Support Services Contract (`reentry-support.clar`)
- Connects formerly incarcerated individuals with resources
- Manages housing, employment, and service referrals
- Tracks progress and outcomes
- Coordinates with support organizations

## Key Features

- **Transparency**: All supervision activities recorded on blockchain
- **Accountability**: Immutable records of compliance and violations
- **Efficiency**: Automated scheduling and coordination
- **Privacy**: Sensitive data encrypted and access-controlled
- **Interoperability**: Contracts work together seamlessly

## Data Types

### Common Types
- \`offender-id\`: Unique identifier for supervised individuals
- \`officer-id\`: Unique identifier for probation officers
- \`timestamp\`: Block height for time tracking
- \`status\`: Current supervision status

### Supervision Statuses
- \`active\`: Currently under supervision
- \`compliant\`: Meeting all requirements
- \`violation\`: Has outstanding violations
- \`completed\`: Successfully completed supervision

## Security Features

- Role-based access control
- Data encryption for sensitive information
- Audit trails for all modifications
- Multi-signature requirements for critical operations

## Getting Started

1. Deploy contracts to Stacks blockchain
2. Initialize with authorized officers and facilities
3. Register supervised individuals
4. Begin scheduling and tracking activities

## Testing

Run the test suite with:
\`\`\`bash
npm test
\`\`\`

## Contract Interactions

Each contract operates independently but shares common data structures for seamless integration. Officers can access all relevant information through a unified interface while maintaining proper access controls.
