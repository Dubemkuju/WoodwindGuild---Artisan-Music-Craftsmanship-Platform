# WoodwindGuild - Artisan Music Craftsmanship Platform

A blockchain-based platform built on Stacks that enables woodwind artisans to showcase their craft mastery, establish guild workshops, and earn recognition through a tokenized reward system.

## Overview

WoodwindGuild creates a decentralized ecosystem where musicians can:
- Complete craft sessions to demonstrate their woodwind instrument skills
- Found and manage guild workshops for teaching and collaboration
- Progress through artisan ranks based on skill and dedication
- Earn WAT (WoodwindGuild Artisan Token) rewards for achievements
- Provide and receive constructive critiques on workshops
- Claim prestigious masteries for exceptional accomplishments

## Token Economics

**WoodwindGuild Artisan Token (WAT)**
- **Symbol**: WAT
- **Decimals**: 6
- **Max Supply**: 52,000 WAT (52,000,000,000 micro-tokens)

### Reward Structure
- **Craft Completion** (Masterful): 3.1 WAT
- **Craft Completion** (Non-masterful): 0.28 WAT
- **Guild Workshop Creation**: 8.2 WAT
- **Mastery Achievement**: 18.5 WAT

## Core Features

### 1. Artisan Profiles

Each artisan maintains a profile tracking their journey:
- **Guild Name**: Custom guild affiliation (up to 18 characters)
- **Craft Rank**: Progression from apprentice → journeyman → craftsman → master → grandmaster
- **Crafts Completed**: Total number of successful craft sessions
- **Guilds Founded**: Number of workshops created
- **Total Craft Time**: Accumulated practice hours
- **Artisan Skill**: Skill rating (1-5 scale)
- **Initiation Date**: When the artisan joined the platform

### 2. Guild Workshops

Guildmasters can create workshops with specific characteristics:
- **Workshop Name**: Unique identifier for the guild (up to 13 characters)
- **Craft Tradition**: Style category (traditional, modern, fusion, innovative, classical)
- **Mastery Level**: Difficulty tier (beginner, skilled, advanced, master, legend)
- **Duration**: Expected session length in minutes
- **Skill Tempo**: Skill points earned per minute (1-10 range)
- **Max Artisans**: Capacity limit for participants
- **Craft Count**: Number of masterful crafts completed
- **Tradition Rating**: Average skill quality of all crafts

### 3. Craft Sessions

Artisans complete craft sessions evaluated on three dimensions:
- **Technique Precision**: Technical execution quality (1-5)
- **Creative Expression**: Innovation and artistry (1-5)
- **Traditional Adherence**: Respect for classical methods (1-5)

A craft is considered **masterful** when the average of all three dimensions is ≥4.

### 4. Workshop Critiques

Community members can provide detailed feedback:
- **Rating**: Overall workshop quality (1-10 scale)
- **Critique Content**: Written feedback (up to 15 characters)
- **Teaching Mastery**: Instruction quality assessment (poor → master)
- **Acclaim Votes**: Community endorsements of helpful critiques

### 5. Guild Masteries

Exceptional achievements unlock special masteries:
- **Craft Virtuoso**: Complete 45+ masterful craft sessions
- **Guild Founder**: Establish 7+ guild workshops

## Contract Functions

### Public Functions

#### `create-workshop`
```clarity
(create-workshop 
  (workshop-name (string-ascii 13)) 
  (craft-tradition (string-ascii 10)) 
  (mastery-level (string-ascii 9)) 
  (duration uint) 
  (skill-tempo uint) 
  (max-artisans uint))
```
Creates a new guild workshop and awards 8.2 WAT to the founder.

#### `complete-craft`
```clarity
(complete-craft 
  (workshop-id uint) 
  (craft-technique (string-ascii 10)) 
  (session-time uint) 
  (technique-precision uint) 
  (creative-expression uint) 
  (traditional-adherence uint) 
  (craft-notes (string-ascii 15)))
```
Records a craft session and awards tokens based on quality (3.1 WAT for masterful, 0.28 WAT otherwise).

#### `write-critique`
```clarity
(write-critique 
  (workshop-id uint) 
  (rating uint) 
  (critique-content (string-ascii 15)) 
  (teaching-mastery (string-ascii 7)))
```
Submits a critique for a workshop. One critique per user per workshop.

#### `vote-acclaim`
```clarity
(vote-acclaim (workshop-id uint) (critic principal))
```
Endorses a helpful critique (cannot vote for your own critiques).

#### `update-craft-rank`
```clarity
(update-craft-rank (new-craft-rank (string-ascii 13)))
```
Updates your artisan rank designation.

#### `claim-mastery`
```clarity
(claim-mastery (mastery (string-ascii 15)))
```
Claims a mastery achievement and receives 18.5 WAT reward.

#### `update-guild-name`
```clarity
(update-guild-name (new-guild-name (string-ascii 18)))
```
Updates your guild affiliation name.

### Read-Only Functions

- `get-name()`: Returns token name
- `get-symbol()`: Returns token symbol
- `get-decimals()`: Returns token decimals
- `get-balance(principal)`: Returns token balance for an address
- `get-artisan-profile(principal)`: Retrieves full artisan profile
- `get-guild-workshop(uint)`: Retrieves workshop details
- `get-craft-session(uint)`: Retrieves craft session details
- `get-workshop-critique(uint, principal)`: Retrieves specific critique
- `get-mastery(principal, string)`: Checks mastery achievement status

## Usage Example

### Creating a Workshop
```clarity
(contract-call? .woodwind-guild create-workshop 
  "FluteMasters" 
  "classical" 
  "advanced" 
  u60 
  u7 
  u10)
```

### Completing a Craft Session
```clarity
(contract-call? .woodwind-guild complete-craft 
  u1 
  "vibrato" 
  u45 
  u5 
  u4 
  u5 
  "excellent tone")
```

### Writing a Critique
```clarity
(contract-call? .woodwind-guild write-critique 
  u1 
  u9 
  "inspiring class" 
  "expert")
```

## Error Codes

- `u100`: Owner-only function
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized action
- `u104`: Invalid input parameters

## Development

### Prerequisites
- Stacks blockchain development environment
- Clarity smart contract knowledge
- Clarinet for local testing

### Testing
Deploy to a local testnet or mocknet for testing before mainnet deployment.

### Security Considerations
- All craft ratings must be within valid ranges (1-5 or 1-10)
- One critique per user per workshop to prevent spam
- Token minting respects maximum supply cap
- Mastery requirements are validated before claiming

## Future Enhancements

Potential features for future versions:
- Token transfer functionality between artisans
- Collaborative workshop sessions with multiple artisans
- Time-locked progression systems for ranks
- NFT certificates for mastery achievements
- Reputation-weighted critique voting
- Workshop scheduling and reservation system

## License

[Specify your license here]

## Contributing

[Contribution guidelines]

## Contact

[Project maintainer contact information]

---

**Note**: This contract is designed for the Stacks blockchain and uses Clarity smart contract language. Ensure you understand Clarity and Stacks blockchain principles before deploying or interacting with this contract.
