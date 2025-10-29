# 🚀 Collaborative Project Milestone Funder

A **Clarity smart contract** that enables decentralized funding of collaborative projects through milestone-based contributions. Project creators can set up funding goals for specific milestones, and contributors can fund individual milestones or entire projects.

## ✨ Features

- 📋 **Project Creation**: Create projects with funding goals and descriptions
- 🎯 **Milestone Management**: Break projects into fundable milestones with deadlines
- 💰 **Flexible Funding**: Fund entire projects or specific milestones
- ⏰ **Deadline Enforcement**: Milestones have funding deadlines for accountability
- 🔒 **Secure Withdrawals**: Only project creators can withdraw milestone funds after completion
- 📊 **Progress Tracking**: Monitor funding progress and milestone completion status

## 🛠️ Usage

### Creating a Project
```clarity
(contract-call? .collaborative-project-milestone-funder create-project "My Project" "Project description" u1000000)
```

### Creating a Milestone
```clarity
(contract-call? .collaborative-project-milestone-funder create-milestone u1 "Milestone 1" "Description" u250000 u1000)
```

### Funding a Project
```clarity
(contract-call? .collaborative-project-milestone-funder fund-project u1 u50000)
```

### Funding a Milestone
```clarity
(contract-call? .collaborative-project-milestone-funder fund-milestone u1 u10000)
```

### Completing a Milestone
```clarity
(contract-call? .collaborative-project-milestone-funder complete-milestone u1)
```

### Withdrawing Milestone Funds
```clarity
(contract-call? .collaborative-project-milestone-funder withdraw-milestone-funds u1)
```

## 📖 Core Functions

### Public Functions

| Function | Description |
|----------|-------------|
| `create-project` | Create a new collaborative project |
| `create-milestone` | Add milestones to existing projects |
| `fund-project` | Contribute STX to a project's general fund |
| `fund-milestone` | Contribute STX to specific milestones |
| `complete-milestone` | Mark milestone as completed (creator only) |
| `withdraw-milestone-funds` | Withdraw funds from completed milestones |
| `deactivate-project` | Deactivate a project (creator only) |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-project` | Retrieve project details |
| `get-milestone` | Retrieve milestone details |
| `get-project-contribution` | Get user's contribution to a project |
| `get-milestone-contribution` | Get user's contribution to a milestone |
| `is-milestone-funded` | Check if milestone reached funding goal |
| `get-milestone-funding-progress` | Get funding progress statistics |

## 🔧 Development

### Prerequisites
- [Clarinet](https://docs.hiro.so/stacks/clarinet) installed

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
```bash
clarinet deploy --network testnet
```

## 💡 How It Works

1. **Project Setup**: Creators establish projects with funding goals
2. **Milestone Creation**: Projects are broken into specific, time-bound milestones  
3. **Community Funding**: Contributors fund projects or specific milestones
4. **Progress Tracking**: Real-time monitoring of funding progress
5. **Milestone Completion**: Creators mark milestones complete when goals are met
6. **Fund Withdrawal**: Creators withdraw funds from completed milestones

## 🛡️ Security Features

- ✅ **Authorization Checks**: Only project creators can manage their projects
- ✅ **Fund Validation**: Prevents invalid amounts and duplicate operations
- ✅ **Deadline Enforcement**: Milestone funding respects time constraints
- ✅ **State Management**: Proper tracking of project and milestone states

## 📋 Error Codes

| Code | Description |
|------|-------------|
| `u100` | Not authorized |
| `u101` | Project not found |
| `u102` | Milestone not found |
| `u103` | Insufficient funds |
| `u104` | Milestone already completed |
| `u105` | Milestone not ready |
| `u106` | Invalid amount |
| `u107` | Project already exists |
| `u108` | Funding period ended |
| `u109` | Milestone already funded |

## 🤝 Contributing

Contributions are welcome! Please ensure your code follows the existing patterns and includes appropriate tests.

## 📄 License

This project is open source and available under the MIT License.
