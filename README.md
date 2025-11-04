# Branch-Naming-Overfitter

A sophisticated smart contract ecosystem that derives branch names so descriptive they exceed filesystem limits.

## Overview

Branch-Naming-Overfitter is a Clarity-based smart contract system designed to manage and curate development workflow metadata with artistic precision. The project consists of two specialized contracts that handle ticket transpilation and merge conflict curation.

## System Architecture

### Core Contracts

#### 1. jira-haiku-transpiler
Converts JIRA tickets into poetic 5-7-5 syllable slugs with optional kanban kigo (seasonal words). This contract transforms mundane project management artifacts into aesthetically pleasing branch identifiers that respect the traditional haiku structure while maintaining semantic meaning.

**Key Features:**
- Ticket-to-haiku transpilation
- Syllable counting and validation
- Kanban kigo integration
- Branch name generation with filesystem awareness
- Versioning and metadata tracking

#### 2. merge-conflict-curator
A minimalist approach to merge conflict management that places exactly one marker in a file you forgot existed. This contract operates on the principle that the most important conflicts are the ones hiding in plain sight.

**Key Features:**
- Strategic conflict marker placement
- File discovery and tracking
- Conflict resolution state management
- Curator assignment and permissions
- Historical conflict auditing

## Technology Stack

- **Language:** Clarity (Stacks Blockchain)
- **Development Tool:** Clarinet
- **Testing Framework:** Vitest
- **Smart Contract Platform:** Stacks

## Project Structure

```
Branch-Naming-Overfitter/
├── contracts/
│   ├── jira-haiku-transpiler.clar
│   └── merge-conflict-curator.clar
├── tests/
│   ├── jira-haiku-transpiler.test.ts
│   └── merge-conflict-curator.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Installation

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Clarity development environment
- Node.js and npm (for testing)

### Setup

```bash
# Clone the repository
git clone https://github.com/umarmagi018-prog/Branch-Naming-Overfitter.git

# Navigate to project directory
cd Branch-Naming-Overfitter

# Install dependencies
npm install
```

## Usage

### Check Contract Syntax

```bash
clarinet check
```

### Run Tests

```bash
npm test
```

### Deploy to Devnet

```bash
clarinet integrate
```

## Contract Specifications

### jira-haiku-transpiler

**Public Functions:**
- `transpile-ticket`: Convert ticket to haiku format
- `validate-syllables`: Ensure 5-7-5 structure
- `generate-branch-name`: Create filesystem-safe identifiers
- `add-kigo`: Attach seasonal words to haiku

**Read-Only Functions:**
- `get-haiku`: Retrieve transpiled haiku by ticket ID
- `get-branch-metadata`: Access branch naming metadata

### merge-conflict-curator

**Public Functions:**
- `place-marker`: Insert conflict marker in forgotten file
- `discover-file`: Identify files for marker placement
- `resolve-conflict`: Mark conflict as resolved
- `assign-curator`: Designate conflict resolution responsibility

**Read-Only Functions:**
- `get-conflict-status`: Check conflict state
- `get-curator`: Retrieve assigned curator
- `list-forgotten-files`: Enumerate files with markers

## Development Workflow

1. Create feature branch with haiku-transpiled name
2. Develop smart contract functionality
3. Run `clarinet check` to validate syntax
4. Execute test suite
5. Submit PR with curator-approved conflict resolutions

## Security Considerations

- All contract functions include proper authorization checks
- Input validation prevents malformed data injection
- State transitions are atomic and consistent
- No cross-contract calls minimize attack surface

## Contributing

Please follow the established haiku naming conventions when submitting PRs. All merge conflicts must be curated according to the minimalist placement philosophy.

## License

MIT

## Contact

Project maintained by umarmagi018-prog

---

*"In forgotten files / Exactly one marker waits / Pull request complete"*
