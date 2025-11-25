# PixelPatron - Artist Tipping Smart Contract

A decentralized tipping service built on the Stacks blockchain for supporting digital artists and illustrators with STX tokens.

## Overview

PixelPatron enables direct financial support for digital creators through a transparent, blockchain-based tipping system. Artists can register their profiles and receive tips from supporters, with all transactions recorded on-chain for complete transparency.

## Features

- **Simple Artist Registration** - Artists can register with a single transaction
- **Direct Tipping** - Supporters send STX directly to artists
- **Automatic Fee Distribution** - Platform fee (default 5%) automatically distributed
- **Transaction History** - All tips recorded with timestamps and details
- **Artist Profiles** - Track total tips received and tip counts
- **Profile Management** - Artists can deactivate their profiles
- **Admin Controls** - Platform fee adjustment (capped at 10%)

## Smart Contract Functions

### Public Functions

#### `register-artist`
Registers the caller as an artist on the platform.

**Parameters:** None

**Returns:** `(ok true)`

**Usage:**
```clarity
(contract-call? .pixelpatron register-artist)
```

#### `tip-artist`
Send a tip to an artist.

**Parameters:**
- `artist` (principal) - The artist's wallet address
- `amount` (uint) - Amount of STX to tip (in microSTX)

**Returns:** 
```clarity
(ok {
  tip-id: uint,
  artist-received: uint,
  platform-fee: uint
})
```

**Usage:**
```clarity
(contract-call? .pixelpatron tip-artist 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1000000)
```

#### `deactivate-profile`
Deactivates the caller's artist profile.

**Parameters:** None

**Returns:** `(ok true)`

**Usage:**
```clarity
(contract-call? .pixelpatron deactivate-profile)
```

#### `update-platform-fee` (Admin only)
Updates the platform fee percentage.

**Parameters:**
- `new-fee` (uint) - New fee percentage (max 10)

**Returns:** `(ok true)`

**Usage:**
```clarity
(contract-call? .pixelpatron update-platform-fee u3)
```

### Read-Only Functions

#### `get-artist-profile`
Retrieves an artist's profile information.

**Parameters:**
- `artist` (principal) - The artist's wallet address

**Returns:**
```clarity
(ok {
  total-tips-received: uint,
  tip-count: uint,
  active: bool
})
```

#### `get-tip-details`
Retrieves details of a specific tip transaction.

**Parameters:**
- `tip-id` (uint) - The tip transaction ID

**Returns:**
```clarity
(ok (optional {
  from: principal,
  to: principal,
  amount: uint,
  timestamp: uint
}))
```

#### `get-platform-fee`
Returns the current platform fee percentage.

**Returns:** `(ok uint)`

#### `calculate-fee`
Calculates the platform fee for a given amount.

**Parameters:**
- `amount` (uint) - Amount to calculate fee for

**Returns:** `(ok uint)`

## How It Works

### For Artists

1. **Register** - Call `register-artist` to create your profile
2. **Share Address** - Share your Stacks wallet address with supporters
3. **Receive Tips** - Automatically receive tips minus platform fee
4. **Track Stats** - View your total tips and supporter count

### For Supporters

1. **Find Artist** - Get the artist's Stacks wallet address
2. **Send Tip** - Call `tip-artist` with artist address and amount
3. **Automatic Split** - 95% goes to artist, 5% platform fee (default)
4. **Transaction Record** - Tip is recorded on-chain with unique ID

## Fee Structure

- **Default Platform Fee:** 5%
- **Maximum Platform Fee:** 10%
- **Fee Distribution:** Automatically sent to contract owner
- **Artist Receives:** Tip amount minus platform fee

### Example Transaction

If a supporter tips 1 STX (1,000,000 microSTX):
- Artist receives: 0.95 STX (950,000 microSTX)
- Platform fee: 0.05 STX (50,000 microSTX)

## Error Codes

- `u100` - Unauthorized (caller is not contract owner)
- `u101` - Invalid amount (zero or exceeds limits)
- `u102` - Transfer failed
- `u103` - Artist not found

## Deployment

### Prerequisites

- Stacks wallet with STX for deployment
- Clarinet CLI installed (for testing)

### Deploy Steps

1. Clone the repository
2. Test the contract:
   ```bash
   clarinet test
   ```
3. Deploy to testnet:
   ```bash
   clarinet deploy --testnet
   ```
4. Deploy to mainnet:
   ```bash
   clarinet deploy --mainnet
   ```

## Testing

Create a test file `tests/pixelpatron_test.ts`:

```typescript
import { Clarinet, Tx, Chain, Account, types } from 'https://deno.land/x/clarinet@v1.0.0/index.ts';

Clarinet.test({
    name: "Artist can register",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const artist = accounts.get('wallet_1')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('pixelpatron', 'register-artist', [], artist.address)
        ]);
        
        block.receipts[0].result.expectOk();
    },
});

Clarinet.test({
    name: "Supporter can tip artist",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        const artist = accounts.get('wallet_1')!;
        const supporter = accounts.get('wallet_2')!;
        
        let block = chain.mineBlock([
            Tx.contractCall('pixelpatron', 'register-artist', [], artist.address),
            Tx.contractCall('pixelpatron', 'tip-artist', 
                [types.principal(artist.address), types.uint(1000000)], 
                supporter.address)
        ]);
        
        block.receipts[1].result.expectOk();
    },
});
```

## Security Considerations

- Contract owner is set at deployment and cannot be changed
- Platform fee is capped at 10% maximum
- All transfers are atomic - either complete fully or revert
- Artist profiles default to inactive until registered
- No withdrawal functions - tips go directly to artists

## Roadmap

- [ ] Add withdrawal batching for gas optimization
- [ ] Implement artist verification system
- [ ] Add supporter badges/NFTs for top contributors
- [ ] Multi-token support (SIP-010 tokens)
- [ ] Subscription-based recurring tips
- [ ] Artist portfolio metadata storage


## Support

For issues or questions:
- Open an issue on GitHub

## Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Submit a pull request with tests