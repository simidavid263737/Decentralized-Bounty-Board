# 🎯 Decentralized Bounty Board

A smart contract-based bounty system built on Stacks blockchain where users can post tasks with STX rewards and freelancers can apply to complete them.

## 🚀 Features

- 📝 **Create Bounties**: Post tasks with STX rewards
- 🙋‍♂️ **Apply for Work**: Submit applications with messages
- ✅ **Assignment System**: Creators can assign work to applicants
- 💰 **Secure Payments**: Automatic reward distribution upon approval
- 📊 **User Statistics**: Track earnings and bounties created
- 🏦 **Platform Fees**: Configurable fee system for sustainability

## 🔧 How It Works

### For Bounty Creators 👨‍💼

1. **Create a Bounty**
   ```clarity
   (contract-call? .decentralized-bounty-board create-bounty "Build a website" "Need a responsive landing page" u1000000)
   ```

2. **Review Applications**
   ```clarity
   (contract-call? .decentralized-bounty-board get-application u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
   ```

3. **Assign Work**
   ```clarity
   (contract-call? .decentralized-bounty-board assign-bounty u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
   ```

4. **Approve Completed Work**
   ```clarity
   (contract-call? .decentralized-bounty-board approve-work u1)
   ```

### For Freelancers 👩‍💻

1. **Apply for Bounties**
   ```clarity
   (contract-call? .decentralized-bounty-board apply-for-bounty u1 "I have 5 years experience in web development")
   ```

2. **Submit Work**
   ```clarity
   (contract-call? .decentralized-bounty-board submit-work u1)
   ```

3. **Get Paid**
   Payment is automatically transferred upon work approval!

## 📋 Bounty Lifecycle

```
📝 Open → 🙋‍♂️ Applied → ✅ Assigned → 📤 Submitted → 💰 Completed
                                    ↓
                                  ❌ Rejected (back to Assigned)
```

## 🔍 Read-Only Functions

- `get-bounty(bounty-id)` - Get bounty details
- `get-user-stats(user)` - Get user statistics
- `get-next-bounty-id()` - Get next available bounty ID
- `get-platform-fee-rate()` - Get current platform fee rate
- `calculate-platform-fee(amount)` - Calculate fee for given amount
- `get-application(bounty-id, applicant)` - Get application details

## 💡 Usage Examples

### Check Your Stats 📊
```clarity
(contract-call? .decentralized-bounty-board get-user-stats tx-sender)
```

### View a Bounty 👀
```clarity
(contract-call? .decentralized-bounty-board get-bounty u1)
```

### Cancel a Bounty ❌
```clarity
(contract-call? .decentralized-bounty-board cancel-bounty u1)
```

## 🛡️ Security Features

- ✅ Escrow system - funds locked until work completion
- ✅ Authorization checks - only creators can assign/approve
- ✅ Status validation - prevents invalid state transitions
- ✅ Self-assignment prevention - creators can't assign to themselves
- ✅ Platform fee protection - owner-only fee management

## 🎮 Getting Started

1. Deploy the contract to Stacks testnet
2. Create your first bounty with `create-bounty`
3. Wait for applications from freelancers
4. Assign work and track progress
5. Approve completed work to release payment

## 💰 Platform Economics

- Default platform fee: 2.5% (250 basis points)
- Maximum fee cap: 10%
- Fees collected by contract owner
- Creators pay the posted reward amount
- Freelancers receive reward minus platform fee

## 🔧 Admin Functions

Only contract owner can:
- Set platform fee rate (max 10%)
- Withdraw accumulated platform fees

---

*Built with ❤️ on Stacks blockchain using Clarity smart contracts*
```

**Git Commit Message:**
```
feat: implement decentralized bounty board MVP with STX rewards and application system
```

**GitHub Pull Request Title:**
```
🎯 Add Decentralized Bounty Board Smart Contract MVP
```

**GitHub Pull Request Description:**
```
## 🎯 Decentralized Bounty Board MVP

This PR introduces a complete bounty board system built on Stacks blockchain that enables decentralized task posting and completion with STX rewards.

### ✨ What's Added

- **Smart Contract**: Complete Clarity contract with bounty lifecycle management
- **Core Features**:
  - 📝 Bounty creation with STX escrow
  - 🙋‍♂️ Application system for freelancers  
  - ✅ Work assignment and submission flow
  - 💰 Automatic reward distribution
  - 📊 User statistics tracking
  - 🏦 Platform fee system

### 🔧 Key Functions

- `create-bounty` - Post new tasks with rewards
- `apply-for-bounty` - Submit applications
- `assign-bounty` - Assign work to applicants
- `submit-work` - Mark work as completed
- `approve-work` - Release payment to freelancer
- `cancel-bounty` - Cancel and refund bounties

### 🛡️ Security Features

- Escrow system with locked funds
- Authorization checks for all actions
- Status validation preventing invalid transitions
- Platform fee protection with owner controls

### 📚 Documentation

- Complete README with usage examples
- Function documentation and workflow diagrams
- Security considerations and admin functions

Ready for testing and deployment to Stacks test

