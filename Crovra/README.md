# Crovra - Creative NFT Rewards Platform

## Overview
Crovra is a blockchain-based creative platform where artists mint their work, showcase in galleries, and earn AFC tokens. Build your artistic reputation while getting rewarded for your creativity.

## Features

### 🎨 Artwork Minting
- Mint artworks across multiple forms: sketch, painting, sculpture, digital
- Track creativity scores and artistic growth
- Earn AFC tokens for each creation

### 🖼️ Virtual Galleries
- Curators can open themed galleries
- Set creativity score requirements
- Host time-limited exhibitions

### 💰 Token Rewards
- **Sketch**: 3.5 AFC per piece
- **Painting**: 6 AFC per piece
- **Sculpture**: 7.5 AFC per piece
- **Digital**: 5 AFC per piece

## Smart Contract Functions

### Public Functions
- `mint-artwork` - Create and mint new artwork, earn rewards
- `open-gallery` - Curators open new exhibition spaces
- `join-gallery` - Artists join galleries that match their tier
- `set-artist-alias` - Set your artistic pseudonym

### Read-Only Functions
- `get-coin-balance` - Check your AFC token balance
- `get-artist-info` - View artist profile and statistics
- `get-artwork-details` - Retrieve artwork information
- `get-gallery-details` - View gallery information
- `check-exhibition` - Verify gallery participation status

### Admin Functions
- `authenticate-artwork` - Verify and authenticate submitted artworks

## Getting Started

1. Deploy the contract to Stacks blockchain
2. Set your artist alias with `set-artist-alias`
3. Start minting artworks and earning AFC tokens
4. Join galleries or curate your own exhibitions

## Token Details
- **Name**: ArtForge Coin
- **Symbol**: AFC
- **Max Supply**: 60,000 AFC
- **Decimals**: 6

## Example Usage

```clarity
;; Mint a painting
(contract-call? .artforge mint-artwork "painting" "Sunset Dreams" "Inspired by coastal sunsets" u800)

;; Open a gallery
(contract-call? .artforge open-gallery "Modern Art Collective" "Contemporary abstract works" u5000 u50)

;; Join a gallery
(contract-call? .artforge join-gallery u1)
```

## Artist Tiers
Build your creativity score to unlock higher tiers and access exclusive galleries.

