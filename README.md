# BlueEcon

A comprehensive Clarity smart contract for tracking and managing maritime economy indicators on the Stacks blockchain. BlueEcon provides a decentralized index covering shipping rates, aquaculture production, offshore energy development, and ocean resource utilization.

## Overview

BlueEcon is designed to aggregate and track key performance indicators across four critical sectors of the maritime economy:

- **Shipping Rates**: Global maritime freight and transportation costs
- **Aquaculture**: Fish farming and marine food production metrics
- **Offshore Energy**: Wind, wave, and other ocean-based energy production
- **Ocean Resources**: Mineral extraction, fishing, and other resource development

The contract maintains both current indices and historical data, enabling trend analysis and data-driven decision making for maritime economy stakeholders.

## Features

- **Multi-Sector Index Tracking**: Monitor four distinct maritime economy sectors with independent indices
- **Composite Index Calculation**: Automatic calculation of weighted average across all sectors
- **Historical Data Storage**: Block-height indexed historical records for each sector
- **Authorized Provider System**: Role-based access control for data updates
- **Batch Updates**: Efficient updating of all indices in a single transaction
- **Read-Only Query Functions**: Comprehensive data retrieval without transaction costs
- **Immutable Audit Trail**: All updates recorded on-chain with block height and timestamp

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structure

The contract maintains:
- 4 current index values (uint data variables)
- 4 historical data maps (indexed by block height)
- 1 composite index history map
- 1 authorization map for data providers

All indices are initialized at base value 1000 and accept only positive values.

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd BlueEcon
```

2. Navigate to the contract directory:
```bash
cd BlueEcon_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract with Clarinet:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Query Current Indices

```clarity
;; Get all current indices
(contract-call? .BlueEcon get-all-indices)
;; Returns: (ok { shipping-rate: u1000, aquaculture: u1000, offshore-energy: u1000, ocean-resources: u1000, last-update: u0 })

;; Get composite maritime economy index
(contract-call? .BlueEcon get-composite-index)
;; Returns: (ok u1000)

;; Get specific sector index
(contract-call? .BlueEcon get-shipping-rate)
(contract-call? .BlueEcon get-aquaculture-index)
(contract-call? .BlueEcon get-offshore-energy-index)
(contract-call? .BlueEcon get-ocean-resource-index)
```

### Update Indices (Authorized Providers Only)

```clarity
;; Update single sector
(contract-call? .BlueEcon update-shipping-rate u1050)
(contract-call? .BlueEcon update-aquaculture-index u980)
(contract-call? .BlueEcon update-offshore-energy-index u1120)
(contract-call? .BlueEcon update-ocean-resource-index u1005)

;; Batch update all sectors
(contract-call? .BlueEcon update-all-indices u1050 u980 u1120 u1005)
```

### Manage Authorization

```clarity
;; Add authorized data provider (contract owner only)
(contract-call? .BlueEcon set-authorized-provider 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true)

;; Remove authorization
(contract-call? .BlueEcon set-authorized-provider 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM false)

;; Check authorization status
(contract-call? .BlueEcon is-authorized 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Query Historical Data

```clarity
;; Get shipping rate at specific block height
(contract-call? .BlueEcon get-shipping-history u100)
;; Returns: (ok (some { rate: u1050, timestamp: u100 }))

;; Get composite index history
(contract-call? .BlueEcon get-composite-history u100)
;; Returns detailed snapshot of all indices at specified block

;; Query other sector histories
(contract-call? .BlueEcon get-aquaculture-history u100)
(contract-call? .BlueEcon get-offshore-energy-history u100)
(contract-call? .BlueEcon get-ocean-resource-history u100)
```

## Contract Functions Documentation

### Public Functions

#### `set-authorized-provider`
```clarity
(define-public (set-authorized-provider (provider principal) (authorized bool)))
```
Adds or removes authorized data providers. Only callable by contract owner.

**Parameters:**
- `provider`: Principal address to authorize/deauthorize
- `authorized`: Boolean (true to authorize, false to revoke)

**Returns:** `(ok bool)` on success, `err-owner-only` if caller is not owner

**Access:** Contract owner only

---

#### `update-shipping-rate`
```clarity
(define-public (update-shipping-rate (new-rate uint)))
```
Updates the shipping rate index with new value.

**Parameters:**
- `new-rate`: New shipping rate index value (must be > 0)

**Returns:** `(ok true)` on success

**Errors:**
- `err-unauthorized`: Caller is not authorized
- `err-invalid-value`: Value is zero or negative

**Access:** Authorized providers only

**Side Effects:** Records entry in shipping-history, triggers composite index update

---

#### `update-aquaculture-index`
```clarity
(define-public (update-aquaculture-index (new-index uint)))
```
Updates the aquaculture production index.

**Parameters:**
- `new-index`: New aquaculture index value (must be > 0)

**Returns:** `(ok true)` on success

**Errors:**
- `err-unauthorized`: Caller is not authorized
- `err-invalid-value`: Value is zero or negative

**Access:** Authorized providers only

**Side Effects:** Records entry in aquaculture-history, triggers composite index update

---

#### `update-offshore-energy-index`
```clarity
(define-public (update-offshore-energy-index (new-index uint)))
```
Updates the offshore energy development index.

**Parameters:**
- `new-index`: New offshore energy index value (must be > 0)

**Returns:** `(ok true)` on success

**Errors:**
- `err-unauthorized`: Caller is not authorized
- `err-invalid-value`: Value is zero or negative

**Access:** Authorized providers only

**Side Effects:** Records entry in offshore-energy-history, triggers composite index update

---

#### `update-ocean-resource-index`
```clarity
(define-public (update-ocean-resource-index (new-index uint)))
```
Updates the ocean resource development index.

**Parameters:**
- `new-index`: New ocean resource index value (must be > 0)

**Returns:** `(ok true)` on success

**Errors:**
- `err-unauthorized`: Caller is not authorized
- `err-invalid-value`: Value is zero or negative

**Access:** Authorized providers only

**Side Effects:** Records entry in ocean-resource-history, triggers composite index update

---

#### `update-all-indices`
```clarity
(define-public (update-all-indices (shipping uint) (aquaculture uint) (offshore uint) (ocean uint)))
```
Batch updates all four sector indices in a single transaction.

**Parameters:**
- `shipping`: New shipping rate index
- `aquaculture`: New aquaculture index
- `offshore`: New offshore energy index
- `ocean`: New ocean resource index

**Returns:** `(ok true)` on success

**Errors:**
- `err-unauthorized`: Caller is not authorized
- `err-invalid-value`: Any value is zero or negative

**Access:** Authorized providers only

**Side Effects:** Records entries in all history maps, triggers composite index update

---

### Read-Only Functions

#### `is-authorized`
```clarity
(define-read-only (is-authorized (provider principal)))
```
Checks if a principal is authorized to update indices.

**Parameters:**
- `provider`: Principal address to check

**Returns:** `bool` - true if authorized, false otherwise

---

#### `get-shipping-rate`
```clarity
(define-read-only (get-shipping-rate))
```
Retrieves current shipping rate index.

**Returns:** `(ok uint)` - Current shipping rate index value

---

#### `get-aquaculture-index`
```clarity
(define-read-only (get-aquaculture-index))
```
Retrieves current aquaculture index.

**Returns:** `(ok uint)` - Current aquaculture index value

---

#### `get-offshore-energy-index`
```clarity
(define-read-only (get-offshore-energy-index))
```
Retrieves current offshore energy index.

**Returns:** `(ok uint)` - Current offshore energy index value

---

#### `get-ocean-resource-index`
```clarity
(define-read-only (get-ocean-resource-index))
```
Retrieves current ocean resource index.

**Returns:** `(ok uint)` - Current ocean resource index value

---

#### `get-all-indices`
```clarity
(define-read-only (get-all-indices))
```
Retrieves all current sector indices and last update block.

**Returns:**
```clarity
(ok {
    shipping-rate: uint,
    aquaculture: uint,
    offshore-energy: uint,
    ocean-resources: uint,
    last-update: uint
})
```

---

#### `get-composite-index`
```clarity
(define-read-only (get-composite-index))
```
Calculates and returns the composite maritime economy index (average of all four sectors).

**Returns:** `(ok uint)` - Composite index value

**Calculation:** `(shipping + aquaculture + offshore-energy + ocean-resources) / 4`

---

#### `get-shipping-history`
```clarity
(define-read-only (get-shipping-history (block-height-value uint)))
```
Retrieves historical shipping rate data at specific block height.

**Parameters:**
- `block-height-value`: Block height to query

**Returns:** `(ok (optional { rate: uint, timestamp: uint }))`

---

#### `get-aquaculture-history`
```clarity
(define-read-only (get-aquaculture-history (block-height-value uint)))
```
Retrieves historical aquaculture data at specific block height.

**Parameters:**
- `block-height-value`: Block height to query

**Returns:** `(ok (optional { index: uint, timestamp: uint }))`

---

#### `get-offshore-energy-history`
```clarity
(define-read-only (get-offshore-energy-history (block-height-value uint)))
```
Retrieves historical offshore energy data at specific block height.

**Parameters:**
- `block-height-value`: Block height to query

**Returns:** `(ok (optional { index: uint, timestamp: uint }))`

---

#### `get-ocean-resource-history`
```clarity
(define-read-only (get-ocean-resource-history (block-height-value uint)))
```
Retrieves historical ocean resource data at specific block height.

**Parameters:**
- `block-height-value`: Block height to query

**Returns:** `(ok (optional { index: uint, timestamp: uint }))`

---

#### `get-composite-history`
```clarity
(define-read-only (get-composite-history (block-height-value uint)))
```
Retrieves complete composite index snapshot at specific block height.

**Parameters:**
- `block-height-value`: Block height to query

**Returns:**
```clarity
(ok (optional {
    composite-value: uint,
    shipping: uint,
    aquaculture: uint,
    offshore-energy: uint,
    ocean-resources: uint,
    timestamp: uint
}))
```

---

#### `get-contract-owner`
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner principal.

**Returns:** `(ok principal)` - Contract owner address

---

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Requested data not found |
| u102 | err-invalid-value | Invalid input value (zero or negative) |
| u103 | err-unauthorized | Caller not authorized to perform operation |

## Deployment Guide

### Local Development (Clarinet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contract BlueEcon ./contracts/BlueEcon.clar
```

3. Interact with contract in console

### Testnet Deployment

1. Configure network settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
stx balance <contract-address> --testnet
```

### Mainnet Deployment

1. Review and audit contract code thoroughly

2. Configure network settings in `settings/Mainnet.toml`

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Document contract address and verify on explorer

### Post-Deployment Steps

1. **Authorize Data Providers**: Call `set-authorized-provider` to authorize trusted principals
2. **Initialize Indices**: Perform initial index updates with baseline values
3. **Establish Update Schedule**: Define frequency and timing for index updates
4. **Monitor Contract**: Set up monitoring for unauthorized access attempts
5. **Document Procedures**: Create operational runbook for authorized providers

## Security Notes

### Access Control

- **Contract Owner Privileges**: Only the contract deployer can authorize/deauthorize data providers
- **Provider Authorization**: Only authorized providers can update indices
- **Immutable Owner**: Contract owner is set at deployment and cannot be changed
- **Transparent Authorization**: Anyone can check authorization status of any principal

### Data Integrity

- **Validation**: All index updates require values greater than zero
- **Atomic Updates**: Batch updates either complete fully or fail entirely
- **Historical Preservation**: Historical data cannot be modified or deleted
- **Timestamp Accuracy**: Uses burn-block-height for reliable timestamping

### Best Practices

1. **Multi-Signature Recommended**: Consider deploying with multi-sig wallet for owner operations
2. **Provider Vetting**: Thoroughly vet all authorized data providers
3. **Regular Audits**: Review authorization list and historical data regularly
4. **Monitoring**: Monitor contract calls for unusual patterns
5. **Data Source Diversity**: Use multiple independent data sources for index calculation
6. **Update Frequency**: Establish consistent update schedule to maintain data reliability
7. **Backup Procedures**: Maintain off-chain backups of historical data
8. **Testing**: Thoroughly test all operations on testnet before mainnet deployment

### Known Limitations

- Historical data maps grow unbounded (consider archival strategy for long-term operation)
- Composite index uses simple average (all sectors weighted equally)
- No mechanism to correct erroneous historical entries
- Authorization changes take effect immediately (no time-lock mechanism)

### Audit Recommendations

Before mainnet deployment, consider professional security audit focusing on:
- Access control implementation
- Data validation logic
- Historical data integrity
- Authorization management
- Edge cases in composite index calculation

## License

This project is provided as-is for evaluation and development purposes. Review and establish appropriate licensing before production use.

## Contributing

Contributions are welcome. Please submit pull requests or open issues for bugs, feature requests, or documentation improvements.

## Support

For questions or issues, please open an issue in the project repository or contact the development team.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
