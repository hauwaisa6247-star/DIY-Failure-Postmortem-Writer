# DIY Failure Postmortem Writer

A blockchain-based system for documenting and analyzing DIY project failures with enterprise-grade sincerity. Built on the Stacks blockchain using Clarity smart contracts.

## Overview

The DIY Failure Postmortem Writer is a decentralized application that helps developers and makers document why their weekend projects didn't quite work out. This system provides structured postmortem analysis with root cause identification and actionable retrospective insights.

## Features

### Root Cause Excavator Contract
- **Failure Documentation**: Record comprehensive failure reports with timestamps
- **Root Cause Analysis**: Distinguish between scope creep, poor planning, technical debt, and existential dread
- **Severity Classification**: Categorize failures by impact level
- **Ownership Tracking**: Link failures to specific project owners
- **Historical Analysis**: Query past failures for pattern recognition

### Retro Action Item Printer Contract
- **Creative Phrasing Engine**: Generate "do less next time" advice in multiple creative variations
- **Action Item Management**: Track retrospective action items with priority levels
- **Status Monitoring**: Follow action items from creation to completion
- **Batch Processing**: Generate multiple action items for comprehensive retrospectives
- **Project Linking**: Associate action items with specific postmortem reports

## Smart Contracts

### `root-cause-excavator.clar`
Handles the core postmortem documentation and root cause analysis functionality. Stores failure reports with detailed metadata including root causes, severity levels, and project context.

### `retro-action-item-printer.clar`
Manages retrospective action items with creative phrasing variations. Provides templated advice for common failure patterns while allowing custom action items.

## Architecture

The system uses two independent smart contracts that work together:

1. **Root Cause Excavator**: Primary data storage for failure reports
2. **Retro Action Item Printer**: Action item generation and tracking system

Both contracts maintain their own state and can operate independently, following a microservices-inspired design pattern on the blockchain.

## Data Structures

### Failure Reports
- Unique report ID
- Project name
- Failure description
- Root cause category
- Severity level
- Timestamp
- Owner principal

### Action Items
- Unique item ID
- Action description
- Creative phrasing template
- Priority level
- Completion status
- Associated report ID
- Creation timestamp

## Use Cases

1. **Weekend Hackathon Retrospectives**: Document what went wrong and why
2. **Startup Pivot Analysis**: Track decision points that led to direction changes
3. **Learning from Failures**: Build a knowledge base of mistakes to avoid
4. **Team Retrospectives**: Collaborative postmortem creation
5. **Pattern Recognition**: Identify recurring failure modes across projects

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/hauwaisa6247-star/DIY-Failure-Postmortem-Writer.git
cd DIY-Failure-Postmortem-Writer

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Start local development environment
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Functions

### Root Cause Excavator
- `create-postmortem`: Create new failure report
- `get-postmortem`: Retrieve specific report
- `update-severity`: Modify severity classification
- `get-failures-by-owner`: Query user's failure history

### Retro Action Item Printer
- `create-action-item`: Generate new action item
- `get-action-item`: Retrieve specific item
- `mark-completed`: Mark action item as done
- `get-creative-phrasing`: Get templated advice
- `get-items-by-report`: Find all items for a postmortem

## Security Considerations

- Contract caller authentication for all write operations
- Input validation on all public functions
- Protected state management
- Immutable failure records (append-only)
- Owner-based access control for updates

## Testing

The project includes comprehensive test coverage for:
- Failure report creation and retrieval
- Root cause categorization
- Action item generation
- Status updates and queries
- Error handling and edge cases

## Roadmap

- [ ] Integration with project management tools
- [ ] AI-powered root cause suggestions
- [ ] Community voting on best postmortems
- [ ] NFT badges for documented failures
- [ ] Analytics dashboard for failure patterns

## Contributing

Contributions welcome! Please read our contributing guidelines and submit pull requests for any enhancements.

## License

MIT License - feel free to use this for your own failure documentation needs.

## Acknowledgments

Built with Clarity on Stacks blockchain. Inspired by countless weekend projects that didn't quite make it to production.

## Contact

- GitHub: [@hauwaisa6247-star](https://github.com/hauwaisa6247-star)
- Project Repository: [DIY-Failure-Postmortem-Writer](https://github.com/hauwaisa6247-star/DIY-Failure-Postmortem-Writer)

---

*"The only real failure is the one from which we learn nothing." - Unless you document it in a blockchain, then at least it's immutable.*
