# 🗳️ Decentralized Voting System

A transparent, tamper-proof voting system built on Ethereum using Solidity. This smart contract enables trustless elections where every vote is verifiable on-chain and results cannot be manipulated.

---

## ✨ Features

- **Role-based access control** — only the contract owner can manage the election lifecycle
- **Three-phase election flow** — Registration → Voting → Ended
- **Voter registration** — the owner whitelists eligible voter addresses
- **One wallet, one vote** — enforced at the contract level; no double-voting possible
- **On-chain results** — vote tallies are publicly readable; no central authority controls the outcome
- **Event logging** — every key action emits an indexed event for easy off-chain indexing

---

## 🛠️ Tech Stack

| Layer        | Technology            |
|--------------|-----------------------|
| Smart Contract | Solidity ^0.8.20    |
| Framework    | Hardhat               |
| Network      | Ethereum / any EVM chain |

---

## 📐 Contract Architecture

```
VotingSystem.sol
│
├── Enums
│   └── ElectionState { Registration, Voting, Ended }
│
├── Structs
│   ├── Candidate { id, name, party, voteCount, exists }
│   └── Voter     { isRegistered, hasVoted, votedCandidateId }
│
├── Mappings
│   ├── mapping(uint256 => Candidate) candidates
│   └── mapping(address => Voter)    voters
│
├── Modifiers
│   ├── onlyOwner
│   ├── inState(ElectionState)
│   ├── onlyRegisteredVoter
│   └── hasNotVoted
│
└── Events
    ├── CandidateAdded
    ├── VoterRegistered
    ├── VoteCast
    ├── ElectionStateChanged
    └── ElectionEnded
```

---

## 🔄 Election Lifecycle

```
[Registration Phase]
    Owner: addCandidate()   → registers candidates
    Owner: registerVoter()  → whitelists voter addresses
    Owner: startVoting()    → moves to Voting phase (min. 2 candidates required)

[Voting Phase]
    Voter: castVote(id)     → registered voters cast exactly one vote
    Owner: endElection()    → closes voting, emits winner

[Ended]
    Anyone: getWinner()     → view the final result on-chain
```

---

## 🚀 Getting Started

### Prerequisites

- Node.js v18+
- npm or yarn

### Installation

```bash
git clone https://github.com/Kikobazz123/learn-voting-system.git
cd learn-voting-system
npm install
cp .env.example .env
```

### Compile

```bash
npx hardhat compile
```

### Tests

There is no automated test suite yet; `npx hardhat test` finds nothing to run.

### Deploy (Local)

```bash
# Terminal 1 — start a local node (serves LOCAL_RPC_URL from .env)
npx hardhat node

# Terminal 2 — deploy
npx hardhat run scripts/deploy.js --network localhost
```

### Deploy (Testnet — e.g. Sepolia)

1. Fill in `SEPOLIA_RPC_URL` and `PRIVATE_KEY` in `.env` (use a throwaway testnet wallet).

2. Run:
```bash
npx hardhat run scripts/deploy.js --network sepolia
```

---

## 📖 Key Functions

### Owner Functions

| Function | Description |
|----------|-------------|
| `addCandidate(name, party)` | Register a candidate (Registration phase only) |
| `registerVoter(address)` | Whitelist a voter address |
| `startVoting()` | Open the ballot (requires ≥ 2 candidates) |
| `endElection()` | Close the ballot and emit the winner |

### Voter Functions

| Function | Description |
|----------|-------------|
| `castVote(candidateId)` | Cast one vote for a candidate |

### View Functions

| Function | Description |
|----------|-------------|
| `getCandidate(id)` | Get details for a single candidate |
| `getAllCandidates()` | Get all candidates and their vote tallies |
| `getVoterStatus(address)` | Check registration and voting status |
| `getWinner()` | Get the current leader / final winner |
| `getTotalVotes()` | Total votes cast so far |
| `getStateName()` | Human-readable current phase |

---

## 🔒 Security Considerations

- Uses `immutable` for the owner address — cannot be changed after deployment
- All state transitions are guarded by `inState` modifier — prevents out-of-order actions
- `require` guards on every input — no silent failures
- No floating-point arithmetic — avoids rounding vulnerabilities
- Events are indexed for efficient off-chain querying

---

## 🗺️ Roadmap

- [ ] Add ERC-20 token-weighted voting
- [ ] Integrate Chainlink VRF for verifiably random tiebreaking
- [ ] Build a React + ethers.js frontend
- [ ] Add multi-election support (factory pattern)
- [ ] Deploy verified contract to Etherscan

---

## 📄 License

MIT — see [LICENSE](LICENSE) for details.

---

> Built as part of my Solidity learning journey. Feedback and PRs welcome!
