# Rewaro Smart Contract

A Clarity smart contract for managing gaming rewards, player deposits, and tournament operations on the Stacks blockchain.

## Overview

Rewaro is a decentralized gaming rewards vault that allows players to stake STX tokens and claim prizes based on their gaming performance. The contract includes verification mechanisms, maintenance modes, and comprehensive tracking of player activities.

## Features

- **Player Staking**: Players can deposit STX tokens into the vault
- **Prize Distribution**: Verified players can claim prizes from the vault
- **Player Verification**: Game master can verify/revoke player eligibility
- **Emergency Distribution**: Game master can distribute prizes directly to winners
- **Maintenance Mode**: Vault operations can be paused for maintenance
- **Comprehensive Tracking**: Full statistics and player activity monitoring

## Contract Architecture

### Constants

- `GAME_MASTER`: The principal who deployed the contract (has administrative privileges)
- Error codes for various failure scenarios (200-205)

### Data Storage

- **Variables**: Coin reserves, maintenance status, total stakes, total prizes claimed
- **Maps**: Verified players, player stakes, prize claims

## Functions

### Administrative Functions (Game Master Only)

#### `launch-game-vault()`
Initializes the game vault and verifies the game master.
- **Access**: Game Master only
- **Returns**: `(ok true)` on success

#### `verify-player(player)`
Verifies a player for prize claims.
- **Parameters**: `player` (principal) - The player to verify
- **Access**: Game Master only
- **Returns**: `(ok true)` on success
- **Error**: `ERR_PLAYER_ALREADY_VERIFIED` if player is already verified

#### `revoke-player-verification(player)`
Revokes a player's verification status.
- **Parameters**: `player` (principal) - The player to revoke
- **Access**: Game Master only
- **Returns**: `(ok true)` on success
- **Error**: `ERR_PLAYER_NOT_VERIFIED` if player is not verified

#### `set-maintenance-mode(maintenance-active)`
Toggles vault maintenance mode.
- **Parameters**: `maintenance-active` (bool) - True to enable maintenance mode
- **Access**: Game Master only
- **Returns**: `(ok maintenance-active)` on success

#### `distribute-emergency-prize(prize-amount, winner)`
Distributes prizes directly to a winner (emergency function).
- **Parameters**: 
  - `prize-amount` (uint) - Amount of STX to distribute
  - `winner` (principal) - Recipient of the prize
- **Access**: Game Master only
- **Returns**: `(ok prize-amount)` on success

### Player Functions

#### `stake-coins(coin-amount)`
Allows players to stake STX tokens in the vault.
- **Parameters**: `coin-amount` (uint) - Amount of STX to stake
- **Access**: Any user
- **Returns**: `(ok coin-amount)` on success
- **Errors**: 
  - `ERR_INVALID_STAKE` if amount is 0
  - `ERR_VAULT_MAINTENANCE` if vault is under maintenance

#### `claim-prize(prize-amount)`
Allows verified players to claim prizes from the vault.
- **Parameters**: `prize-amount` (uint) - Amount of STX to claim
- **Access**: Verified players and Game Master
- **Returns**: `(ok prize-amount)` on success
- **Errors**:
  - `ERR_ACCESS_DENIED` if player is not verified
  - `ERR_INSUFFICIENT_COINS` if vault has insufficient funds
  - `ERR_VAULT_MAINTENANCE` if vault is under maintenance

### Read-Only Functions

#### `get-coin-reserves()`
Returns the current STX reserves in the vault.
- **Returns**: `uint` - Current reserves

#### `get-vault-stats()`
Returns comprehensive vault statistics.
- **Returns**: Object containing:
  - `reserves`: Current STX reserves
  - `maintenance`: Maintenance status
  - `total-stakes`: Total STX staked by all players
  - `total-prizes`: Total STX distributed as prizes

#### `check-player-status(player)`
Checks if a player is verified.
- **Parameters**: `player` (principal) - Player to check
- **Returns**: `bool` - True if player is verified

#### `get-player-stakes(player)`
Returns total stakes for a specific player.
- **Parameters**: `player` (principal) - Player to query
- **Returns**: `uint` - Total STX staked by the player

#### `get-player-prizes(player)`
Returns total prizes claimed by a specific player.
- **Parameters**: `player` (principal) - Player to query
- **Returns**: `uint` - Total STX claimed by the player

#### `get-game-master()`
Returns the game master's principal.
- **Returns**: `principal` - The game master's address

#### `is-under-maintenance()`
Returns the current maintenance status.
- **Returns**: `bool` - True if vault is under maintenance

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 200 | `ERR_ACCESS_DENIED` | User lacks required permissions |
| 201 | `ERR_INSUFFICIENT_COINS` | Vault has insufficient STX reserves |
| 202 | `ERR_INVALID_STAKE` | Invalid stake amount (must be > 0) |
| 203 | `ERR_VAULT_MAINTENANCE` | Vault is under maintenance |
| 204 | `ERR_PLAYER_ALREADY_VERIFIED` | Player is already verified |
| 205 | `ERR_PLAYER_NOT_VERIFIED` | Player is not verified |

## Usage Examples

### Deploying and Initializing

```clarity
;; Deploy the contract (tx-sender becomes GAME_MASTER)
(contract-call? .gamevault launch-game-vault)
```

### Player Operations

```clarity
;; Stake 1000 microSTX
(contract-call? .gamevault stake-coins u1000000)

;; Claim 500 microSTX prize (only if verified)
(contract-call? .gamevault claim-prize u500000)
```

### Administrative Operations

```clarity
;; Verify a player
(contract-call? .gamevault verify-player 'SP1ABCD...)

;; Enable maintenance mode
(contract-call? .gamevault set-maintenance-mode true)

;; Emergency prize distribution
(contract-call? .gamevault distribute-emergency-prize u1000000 'SP1WINNER...)
```

### Querying Information

```clarity
;; Get vault statistics
(contract-call? .gamevault get-vault-stats)

;; Check player verification status
(contract-call? .gamevault check-player-status 'SP1PLAYER...)

;; Get player's total stakes
(contract-call? .gamevault get-player-stakes 'SP1PLAYER...)
```

## Security Considerations

1. **Game Master Privileges**: The game master has significant control over the contract. Ensure the deploying account is secure.

2. **Verification Process**: Only verified players can claim prizes. Implement a robust off-chain verification process.

3. **Maintenance Mode**: Use maintenance mode sparingly and communicate with users before enabling it.

4. **Reserve Management**: Monitor vault reserves to ensure sufficient funds for prize distributions.

## Integration Guide

### For Game Developers

1. Deploy the GameVault contract
2. Call `launch-game-vault()` to initialize
3. Implement player verification logic in your game
4. Use `verify-player()` to enable prize claims for winners
5. Monitor vault reserves and refill as needed

### For Players

1. Stake STX using `stake-coins()` to participate
2. Play games to earn verification
3. Claim prizes using `claim-prize()` once verified
4. Monitor your stats using read-only functions

## Development and Testing

This contract is written in Clarity and can be tested using:
- Clarinet for local development
- Stacks testnet for integration testing
- Stacks mainnet for production deployment