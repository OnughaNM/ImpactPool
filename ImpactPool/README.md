# ImpactPool

A decentralized social impact funding platform built on Stacks blockchain, enabling transparent impact investment with quadratic capital matching secured by Bitcoin's proof-of-work.

## Overview

ImpactPool revolutionizes social impact funding by implementing quadratic capital matching for outcome-based initiatives. Organizations can establish impact programs with measurable outcomes, allowing investors to direct capital toward social good while benefiting from community leverage that amplifies broad participation.

## Features

- **Impact Programs**: Create time-bound social impact initiatives
- **Capital Pools**: Aggregate matching funds for outcome amplification
- **Outcome Tracking**: Define measurable social impact outcomes
- **Quadratic Matching**: Fair capital distribution favoring community consensus
- **Investment Records**: Immutable blockchain history of impact investments
- **Transparent Distribution**: On-chain verification of capital allocation

## How It Works

ImpactPool uses quadratic funding for impact investment:
- Organizations establish programs and outcomes
- Community members invest in specific outcomes
- Capital pool provides leverage using quadratic formula
- Final distribution = Direct investments + Leverage multiplier
- Formula uses `sqrt(investor_count)` to reward collective support
- Prevents single large donors from dominating allocation

## Smart Contract Functions

### Public Functions

#### `establish-program`
Create a new impact investment program.

```clarity
(establish-program 
    (program-title (string-ascii 50))
    (program-description (string-ascii 500))
    (duration-blocks uint))
```

**Parameters:**
- `program-title`: Program name/identifier
- `program-description`: Detailed program goals and impact metrics
- `duration-blocks`: Program duration in Stacks blocks

**Returns:** Program ID (uint)

#### `allocate-capital`
Contribute STX to the capital matching pool.

```clarity
(allocate-capital (program-id uint) (amount uint))
```

**Parameters:**
- `program-id`: Target impact program
- `amount`: STX amount to contribute (in micro-STX)

#### `define-outcome`
Create a measurable outcome within a program.

```clarity
(define-outcome
    (program-id uint)
    (program-title (string-ascii 50))
    (program-description (string-ascii 500)))
```

**Parameters:**
- `program-id`: Parent impact program
- `program-title`: Outcome title
- `program-description`: Outcome metrics and success criteria

**Returns:** Outcome ID (uint)

#### `make-investment`
Invest in a specific social impact outcome.

```clarity
(make-investment (program-id uint) (outcome-id uint) (amount uint))
```

**Parameters:**
- `program-id`: Program containing the outcome
- `outcome-id`: Outcome to support
- `amount`: STX investment amount

**Access:** One investment per investor per outcome

#### `finalize-program`
Close program and enable capital distribution.

```clarity
(finalize-program (program-id uint))
```

**Access:** Lead organization only

#### `distribute-capital`
Claim outcome funding after program finalizes.

```clarity
(distribute-capital (program-id uint) (outcome-id uint))
```

**Access:** Outcome implementer only

#### `adjust-operating-fee`
Modify platform operating fee (admin only).

```clarity
(adjust-operating-fee (new-fee uint))
```

**Access:** Contract admin only

### Read-Only Functions

#### `get-impact-program`
Retrieve complete program information.

```clarity
(get-impact-program (program-id uint))
```

#### `get-outcome`
Get detailed outcome data.

```clarity
(get-outcome (program-id uint) (outcome-id uint))
```

#### `get-investment-record`
Check specific investment details.

```clarity
(get-investment-record (program-id uint) (outcome-id uint) (investor principal))
```

#### `get-program-counter`
Get total number of programs created.

```clarity
(get-program-counter)
```

#### `get-outcome-count`
Get number of outcomes in a program.

```clarity
(get-outcome-count (program-id uint))
```

#### `calculate-leverage-multiplier`
Calculate capital pool leverage for an outcome.

```clarity
(calculate-leverage-multiplier (program-id uint) (outcome-id uint))
```

## Use Cases

- **Education Programs**: Fund literacy and skills training initiatives
- **Healthcare Access**: Support community health interventions
- **Environmental Projects**: Back sustainability and conservation efforts
- **Poverty Alleviation**: Invest in economic empowerment programs
- **Housing Initiatives**: Fund affordable housing development
- **Food Security**: Support nutrition and agriculture projects

## Quadratic Capital Formula

ImpactPool uses quadratic matching to amplify community preferences:

```
Leverage Multiplier = sqrt(investor_count) × base_amount
Total Distribution = Direct Investments + Leverage Multiplier
```

This formula:
- Rewards outcomes with broad community support
- Reduces influence of large individual donors
- Creates more democratic capital allocation
- Encourages grassroots participation
- Aligns funding with collective priorities

## Error Codes

- `u100`: Admin-only operation
- `u101`: Program or outcome not found
- `u102`: Already exists
- `u103`: Invalid amount
- `u104`: Program not active
- `u105`: Program has finished
- `u106`: Already invested
- `u107`: Unauthorized action

## Getting Started

### Prerequisites

- Stacks blockchain access
- Clarity development environment
- Stacks wallet with STX for participation

### Deployment

```bash
clarinet contract deploy impact-pool
```

## Security Considerations

- All investments permanently recorded on blockchain
- One investment per wallet per outcome prevents gaming
- Quadratic formula reduces whale influence
- Organizations can only finalize after conclusion
- Only implementers can distribute outcome capital
- Capital pool secured in contract until finalization

## Architecture

ImpactPool uses efficient data structures:
- **impact-programs**: Program metadata and state
- **outcomes**: Outcome details and investment tallies
- **investment-records**: Individual investment history
- **outcome-counter**: Efficient outcome tracking

## Best Practices

- **Clear Metrics**: Define specific, measurable outcomes
- **Realistic Goals**: Set achievable impact targets
- **Regular Updates**: Communicate progress to investors
- **Capital Pool**: Size pool appropriately for leverage effect
- **Outcome Specificity**: Balance granularity with manageability
- **Stakeholder Engagement**: Involve communities in outcome definition
