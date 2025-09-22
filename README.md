# 🏥 Blockchain-enabled Medical Supply Chain

A comprehensive smart contract built on Stacks blockchain to track and verify medical supplies throughout the entire supply chain from manufacturers to end users.

## 🚀 Features

### 🏭 Manufacturer Management
- **Registration**: Manufacturers can register with their license information
- **Verification**: Contract owner can verify legitimate manufacturers
- **Authorization Control**: Only verified manufacturers can create products

### 💊 Product & Batch Tracking  
- **Product Creation**: Manufacturers can create product records with detailed metadata
- **Batch Management**: Track individual batches with manufacturing dates, expiry dates, and quantities
- **Temperature Monitoring**: Record temperature requirements for sensitive medical supplies

### 📦 Supply Chain Transparency
- **Multi-party Authorization**: Separate authorization for distributors, retailers, and hospitals
- **Transfer Tracking**: Complete audit trail of product movement through the supply chain
- **Location & Condition Logging**: Track location, temperature, and humidity during transfers

### 🔐 Security & Control
- **Expiry Checking**: Prevent transfer of expired products
- **Authorization Validation**: Ensure only authorized parties can receive products
- **Contract Pause**: Emergency pause functionality for the contract owner
- **Supply Log Verification**: Recipients can verify supply chain logs

## 📋 Contract Functions

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-manufacturer` | Get manufacturer information | Manufacturer details or none |
| `get-product` | Get product information by ID | Product details or none |
| `get-batch` | Get batch information by ID | Batch details or none |
| `get-supply-log` | Get supply chain log entry | Log details or none |
| `is-authorized-distributor` | Check if address is authorized distributor | Boolean |
| `is-authorized-retailer` | Check if address is authorized retailer | Boolean |
| `is-authorized-hospital` | Check if address is authorized hospital | Boolean |
| `is-contract-paused` | Check if contract is paused | Boolean |
| `is-batch-expired` | Check if batch has expired | Boolean |
| `get-batch-status` | Get current status of batch | Status string or none |

### Public Functions

#### 👨‍⚕️ Manufacturer Functions
- `register-manufacturer(name, license-number)` - Register as a manufacturer
- `create-product(name, description, category, price)` - Create a new product
- `create-batch(product-id, quantity, manufacturing-date, expiry-date, temperature-range)` - Create product batch

#### 🔧 Admin Functions (Contract Owner Only)
- `verify-manufacturer(manufacturer)` - Verify a registered manufacturer
- `authorize-distributor(distributor)` - Authorize a distributor
- `authorize-retailer(retailer)` - Authorize a retailer  
- `authorize-hospital(hospital)` - Authorize a hospital
- `pause-contract()` - Pause contract operations
- `unpause-contract()` - Resume contract operations
- `revoke-distributor(distributor)` - Revoke distributor authorization
- `revoke-retailer(retailer)` - Revoke retailer authorization
- `revoke-hospital(hospital)` - Revoke hospital authorization

#### 📊 Supply Chain Functions
- `transfer-batch(batch-id, to-holder, location, temperature, humidity)` - Transfer batch to authorized party
- `confirm-receipt(batch-id)` - Confirm receipt of transferred batch
- `verify-supply-log(log-id)` - Verify a supply chain log entry

## 🛠️ Usage Example

### 1. 🏭 Manufacturer Registration
```clarity
;; Manufacturer registers
(contract-call? .medical-supply-chain register-manufacturer "PharmaCorp Inc" "LIC123456")

;; Contract owner verifies manufacturer
(contract-call? .medical-supply-chain verify-manufacturer 'SP1MANUFACTURER...)
```

### 2. 💊 Create Product & Batch
```clarity
;; Create a new product
(contract-call? .medical-supply-chain create-product 
  "Insulin Pen" 
  "Fast-acting insulin delivery system" 
  "Diabetes" 
  u1000000)

;; Create a batch of the product
(contract-call? .medical-supply-chain create-batch 
  u1      ;; product-id
  u500    ;; quantity
  u1000   ;; manufacturing-date (block height)
  u2000   ;; expiry-date (block height)
  "2-8C") ;; temperature-range
```

### 3. 🚚 Authorize Supply Chain Partners
```clarity
;; Contract owner authorizes supply chain participants
(contract-call? .medical-supply-chain authorize-distributor 'SP1DISTRIBUTOR...)
(contract-call? .medical-supply-chain authorize-retailer 'SP1RETAILER...)
(contract-call? .medical-supply-chain authorize-hospital 'SP1HOSPITAL...)
```

### 4. 📦 Transfer Products Through Supply Chain
```clarity
;; Manufacturer transfers to distributor
(contract-call? .medical-supply-chain transfer-batch 
  u1                    ;; batch-id
  'SP1DISTRIBUTOR...    ;; to-holder
  "Distribution Center A" ;; location
  5                     ;; temperature (celsius)
  u45)                  ;; humidity (percentage)

;; Distributor confirms receipt
(contract-call? .medical-supply-chain confirm-receipt u1)

;; Distributor transfers to hospital
(contract-call? .medical-supply-chain transfer-batch 
  u1 
  'SP1HOSPITAL... 
  "City General Hospital" 
  4 
  u40)
```

## 🔒 Security Features

- **Owner-only Administration**: Critical functions restricted to contract deployer
- **Expiry Validation**: Automatic prevention of expired product transfers
- **Authorization Checks**: Multi-level authorization system for supply chain participants
- **Pause Mechanism**: Emergency stop functionality
- **Immutable Audit Trail**: All transfers permanently recorded on blockchain

## 📈 Benefits

- ✅ **Traceability**: Complete product journey from manufacture to patient
- ✅ **Anti-counterfeiting**: Blockchain verification prevents fake products
- ✅ **Compliance**: Automated compliance with temperature and expiry requirements
- ✅ **Transparency**: All stakeholders can verify product authenticity
- ✅ **Efficiency**: Automated verification reduces manual oversight
- ✅ **Trust**: Immutable records build trust across supply chain

## 🚀 Getting Started

1. **Deploy Contract**: Deploy to Stacks blockchain
2. **Register Manufacturers**: Have manufacturers register with license info
3. **Verify Manufacturers**: Contract owner verifies legitimate manufacturers
4. **Authorize Partners**: Authorize distributors, retailers, and hospitals
5. **Start Tracking**: Begin creating products and tracking their journey

## 🏗️ Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Local Testing
```bash
# Check contract syntax
clarinet check

# Run tests  
npm install
npm test

# Start local development environment
clarinet integrate
```

## 📝 Error Codes

| Code | Description |
|------|-------------|
| u100 | ERR_UNAUTHORIZED - Insufficient permissions |
| u101 | ERR_NOT_FOUND - Resource not found |
| u102 | ERR_ALREADY_EXISTS - Resource already exists |
| u103 | ERR_INVALID_TRANSITION - Invalid state transition |
| u104 | ERR_EXPIRED - Product has expired |
| u105 | ERR_INSUFFICIENT_BALANCE - Not used in current implementation |


## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋‍♂️ Support

For questions or support, please open an issue in the GitHub repository.

---

*Built with ❤️ for healthcare transparency and security*