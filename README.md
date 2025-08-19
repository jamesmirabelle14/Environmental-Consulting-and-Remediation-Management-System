# Environmental Consulting and Remediation Management System

A comprehensive blockchain-based system for managing environmental site assessments, contamination monitoring, remediation progress, and regulatory compliance reporting using Clarity smart contracts on the Stacks blockchain.

## System Overview

This system provides a transparent, immutable, and secure platform for environmental consulting firms, regulatory agencies, and stakeholders to manage the complete lifecycle of environmental remediation projects.

### Key Features

- **Environmental Site Assessments**: Comprehensive tracking of site conditions, contamination levels, and assessment reports
- **Contamination Monitoring**: Real-time monitoring data storage with historical tracking capabilities
- **Remediation Progress Tracking**: Milestone-based progress tracking with automated status updates
- **Regulatory Compliance Reporting**: Automated compliance checks and regulatory submission management
- **Cost Allocation & Management**: Transparent project budgeting, expense tracking, and financial reporting
- **Secure Data Sharing**: Controlled access to environmental data for regulatory agencies and stakeholders
- **Long-term Monitoring**: Post-remediation monitoring and maintenance planning

## Smart Contract Architecture

The system consists of five interconnected Clarity smart contracts:

### 1. Environmental Assessment Contract (`environmental-assessment.clar`)
- Site registration and assessment data management
- Contamination level tracking and historical records
- Assessment report storage and validation
- Site status management (active, under-assessment, remediation-required, etc.)

### 2. Remediation Tracking Contract (`remediation-tracking.clar`)
- Remediation project lifecycle management
- Milestone tracking and progress reporting
- Contractor assignment and performance monitoring
- Timeline management and deadline tracking

### 3. Compliance Reporting Contract (`compliance-reporting.clar`)
- Regulatory requirement tracking
- Automated compliance status checks
- Report generation and submission management
- Violation tracking and resolution monitoring

### 4. Cost Management Contract (`cost-management.clar`)
- Project budget allocation and tracking
- Expense categorization and approval workflows
- Financial reporting and audit trails
- Cost-per-milestone analysis

### 5. Data Sharing Contract (`data-sharing.clar`)
- Access control and permission management
- Secure data sharing with regulatory agencies
- Audit logging for data access
- Privacy controls and data anonymization

## Data Types and Structures

### Site Assessment Data
- Site ID, location coordinates, and property details
- Contamination types and concentration levels
- Assessment dates and responsible parties
- Risk assessment scores and recommendations

### Remediation Project Data
- Project phases and milestones
- Contractor information and certifications
- Equipment and methodology tracking
- Progress metrics and completion status

### Compliance Data
- Regulatory framework requirements
- Submission deadlines and status
- Compliance scores and violation records
- Corrective action plans

### Financial Data
- Budget allocations by category
- Actual vs. planned expenditures
- Payment schedules and approvals
- Cost-effectiveness metrics

## Security Features

- **Role-based Access Control**: Different permission levels for consultants, regulators, and stakeholders
- **Data Integrity**: Immutable record keeping with cryptographic verification
- **Audit Trails**: Complete transaction history for all system interactions
- **Privacy Protection**: Selective data sharing with appropriate access controls

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for contract deployment

### Installation
\`\`\`bash
# Clone the repository
git clone <repository-url>
cd environmental-remediation-contracts

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
\`\`\`

### Contract Deployment
\`\`\`bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet (production)
clarinet deploy --mainnet
\`\`\`

## Testing

The system includes comprehensive test coverage using Vitest:

\`\`\`bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Generate coverage report
npm run test:coverage
\`\`\`

## Usage Examples

### Registering a New Site
```clarity
(contract-call? .environmental-assessment register-site 
  "SITE-001" 
  "Industrial Complex A" 
  {latitude: 40.7128, longitude: -74.0060}
  (list "lead" "mercury" "petroleum"))
