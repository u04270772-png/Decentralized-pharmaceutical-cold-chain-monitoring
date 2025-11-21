# Decentralized Pharmaceutical Cold-Chain Monitoring

## Overview

This project ensures that temperature-sensitive pharmaceuticals (like vaccines and biologics) remain within required ranges during storage and transit. It uses tamper-evident, on-chain anchoring of IoT sensor data and automated rules for detecting temperature excursions.

A vaccine distribution network shipping doses to 10,000 clinics can use this system to log cold-chain integrity for each shipment lot, with a verifiable trail from manufacturer to point of care.

## Architecture

The Clarinet workspace is structured as:

- `Clarinet.toml` – Clarinet configuration
- `contracts/` – Clarity smart contracts
- `settings/` – network configuration
- `tests/` – test scaffolding
- `package.json`, `tsconfig.json` – tooling for tests and scripts

The system is split into four self-contained contracts (no traits or cross-contract calls):

- `device-and-sensor-registry`
- `shipment-lifecycle`
- `temperature-proof-anchor`
- `excursion-detection-and-claims`

## Contracts

### `device-and-sensor-registry`

Registers IoT temperature loggers and gateways, mapping them to manufacturers, calibration certificates, and public keys.

### `shipment-lifecycle`

Creates shipment records linking product lots, containers, and expected routes. Tracks handoffs between logistics providers.

### `temperature-proof-anchor`

Anchors hashed sensor readings on-chain at regular intervals, proving temperature ranges without exposing raw personal data.

### `excursion-detection-and-claims`

Flags temperature excursions, enforces liability rules between carriers, and triggers automated insurance or refund claims when thresholds are breached.

## Branching strategy

- `main`: Clarinet initialization files, configuration, and this README.
- `development`: All contract implementations and ongoing changes.

## Development notes

- Contracts are written in Clarity (`.clar`) and validated with `clarinet check`.
- No traits or cross-contract calls are used; each contract operates on its own data.
- Off-chain systems handle detailed analytics, notifications, and claim processing.

## Getting started

From the project root:

1. Install dependencies (if needed):
   - `npm install`
2. Run checks:
   - `clarinet check`
3. Run tests (once implemented):
   - `npm test`

