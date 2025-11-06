# ♻️ Blockchain-based Waste Recycling Credits

A Stacks smart contract that incentivizes waste recycling through a blockchain-based credit system. Users can earn credits for recycling different types of waste materials and redeem them for rewards.

## 🌟 Features

- **🗂️ Waste Type Management**: Define different waste types with specific credit rates per kg
- **👥 Validator System**: Trusted validators can verify recycling submissions
- **💰 Credit System**: Earn credits for recycling, transfer them between users
- **🎁 Reward Marketplace**: Redeem credits for various rewards
- **📊 Transaction Tracking**: Complete audit trail of all recycling activities
- **🔧 Admin Functions**: Contract owner can manage waste types, validators, and rewards

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) for running tests

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/Blockchain-based-Waste-Recycling-Credits.git
cd Blockchain-based-Waste-Recycling-Credits
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
npm install
npm test
```

## 📋 Contract Functions

### 🔍 Read-Only Functions

- `get-user-balance(user)` - Get credit balance for a user
- `get-waste-type(waste-type-id)` - Get waste type information
- `get-validator-info(validator)` - Get validator details
- `get-recycling-transaction(transaction-id)` - Get transaction details
- `get-reward(reward-id)` - Get reward information
- `get-total-credits-issued()` - Get total credits in circulation

### 🏗️ Admin Functions (Contract Owner Only)

- `add-waste-type(waste-type-id, name, credits-per-kg)` - Add new waste type
- `update-waste-type-status(waste-type-id, active)` - Enable/disable waste types
- `add-validator(validator-address)` - Add trusted validator
- `deactivate-validator(validator-address)` - Remove validator access
- `add-reward(reward-id, name, description, credits-required, quantity)` - Add rewards
- `update-reward-status(reward-id, active)` - Enable/disable rewards
- `mint-credits(recipient, amount)` - Mint credits directly
- `transfer-ownership(new-owner)` - Transfer contract ownership

### 👤 User Functions

- `submit-recycling(waste-type-id, amount-kg)` - Submit recycling for validation
- `transfer-credits(recipient, amount)` - Send credits to another user
- `redeem-reward(reward-id, quantity)` - Redeem credits for rewards
- `burn-credits(amount)` - Burn your own credits

### 🔐 Validator Functions

- `validate-recycling(transaction-id)` - Validate and approve recycling submissions

## 🔄 Workflow

1. **Setup**: Contract owner adds waste types, validators, and rewards
2. **Recycling**: Users submit recycling activities with waste type and amount
3. **Validation**: Trusted validators verify and approve recycling submissions
4. **Credit Award**: Users receive credits automatically upon validation
5. **Redemption**: Users can redeem credits for available rewards

## 💡 Example Usage

### Adding a Waste Type (Admin)
```clarity
;; Add plastic waste type giving 10 credits per kg
(contract-call? .waste-recycling add-waste-type u1 "Plastic Bottles" u10)
```

### Submitting Recycling
```clarity
;; Submit 5kg of plastic waste (type 1)
(contract-call? .waste-recycling submit-recycling u1 u5)
```

### Validating Recycling (Validator)
```clarity
;; Validate transaction with ID 1
(contract-call? .waste-recycling validate-recycling u1)
```

### Transferring Credits
```clarity
;; Transfer 25 credits to another user
(contract-call? .waste-recycling transfer-credits 'SP2J... u25)
```

### Redeeming Rewards
```clarity
;; Redeem 2 units of reward ID 1
(contract-call? .waste-recycling redeem-reward u1 u2)
```

## 🧪 Testing

The project includes comprehensive tests covering:
- ✅ Basic functionality
- ✅ Access control
- ✅ Error handling
- ✅ Edge cases

Run tests with:
```bash
npm test
```

## 🔒 Security Features

- **Role-based Access Control**: Separate permissions for owners, validators, and users
- **Input Validation**: All inputs are validated before processing
- **Double-spending Prevention**: Credits can only be spent once
- **Audit Trail**: Complete transaction history maintained on-chain

## 🛠️ Error Codes

- `u1001` - Unauthorized access
- `u1002` - Invalid amount
- `u1003` - Insufficient balance
- `u1004` - Invalid waste type
- `u1005` - Reward not found
- `u1006` - Insufficient credits
- `u1007` - Validator not found
- `u1008` - Invalid validator
- `u1009` - Already validated

#

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🌍 Environmental Impact

This smart contract promotes environmental sustainability by:
- 🌱 Incentivizing proper waste recycling
- 📈 Tracking recycling metrics
- 🎯 Rewarding eco-friendly behavior
- 🔄 Creating a circular economy for waste management

---

*Built with ❤️ for a cleaner planet 🌍*
