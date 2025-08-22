# Clarity Library Management System

A comprehensive library management system built with Clarity smart contracts for the Stacks blockchain. This system provides transparent, decentralized management of library operations including book reservations, fine tracking, and community events.

## System Overview

The library management system consists of five interconnected smart contracts:

### 1. Book Management Contract (`book-management.clar`)
- Maintains catalog of books with metadata (title, author, ISBN, category)
- Tracks book availability and location
- Manages book acquisition and removal
- Provides search and filtering capabilities

### 2. Reservation System Contract (`reservation-system.clar`)
- Handles book reservations and checkout process
- Tracks due dates and renewal requests
- Manages reservation queues for popular books
- Enforces borrowing limits per user

### 3. Fine Management Contract (`fine-management.clar`)
- Calculates overdue fines automatically
- Processes fine payments in STX
- Tracks payment history and outstanding balances
- Provides fine waiver capabilities for administrators

### 4. Digital Resources Contract (`digital-resources.clar`)
- Manages access to digital books and media
- Tracks device registrations and limits
- Handles digital lending periods
- Coordinates with physical book system

### 5. Community Events Contract (`community-events.clar`)
- Manages library events and programs
- Handles event registration and capacity limits
- Tracks attendance and participation
- Supports recurring events and series

## Key Features

- **Transparent Operations**: All transactions recorded on blockchain
- **Automated Fine Calculation**: Smart contract handles overdue penalties
- **Decentralized Governance**: Community-driven decision making
- **Digital Integration**: Seamless physical and digital resource management
- **Event Management**: Complete community program coordination

## User Roles

- **Library Members**: Borrow books, pay fines, register for events
- **Librarians**: Manage catalog, process returns, organize events
- **Administrators**: System configuration, user management, policy updates

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for transactions

### Installation
\`\`\`bash
git clone <repository-url>
cd clarity-library-system
npm install
clarinet check
\`\`\`

### Running Tests
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Contract Interactions

### For Library Members
- Reserve books: `(reserve-book book-id)`
- Return books: `(return-book book-id)`
- Pay fines: `(pay-fine amount)`
- Register for events: `(register-for-event event-id)`

### For Librarians
- Add books: `(add-book title author isbn category)`
- Process returns: `(process-return book-id member-id)`
- Create events: `(create-event title date capacity)`

### For Administrators
- Set policies: `(update-policy policy-type value)`
- Manage users: `(update-user-role user-id role)`
- System maintenance: `(system-maintenance action)`

## Data Privacy

The system maintains user privacy while ensuring transparency:
- Personal information stored off-chain
- Only transaction hashes and IDs on blockchain
- GDPR compliance through data minimization
- User consent mechanisms built-in

## Contributing

1. Fork the repository
2. Create feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit pull request

## License

MIT License - see LICENSE file for details

## Support

For technical support or questions:
- Create GitHub issue
- Contact library administration
- Join community Discord
