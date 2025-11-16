# Municipal Crosswalk Pedestrian Signal Timing

## Overview

A traffic engineering platform designed to calculate crossing times, adjust signal timing, and ensure pedestrian safety at municipal crosswalks. This smart contract system manages pedestrian signal configurations, timing calculations, and safety compliance for urban traffic management.

## Problem Statement

Municipal traffic engineers face challenges in:
- Calculating appropriate pedestrian crossing times based on crosswalk dimensions
- Accommodating mobility-impaired pedestrians who need additional time
- Adjusting signal timing to meet safety standards
- Ensuring adequate clearance intervals for pedestrian safety
- Maintaining compliance with traffic engineering guidelines

## Solution

This Clarity smart contract provides a decentralized system for:
- Managing crosswalk configurations and signal timing parameters
- Calculating minimum crossing times based on distance and walking speeds
- Tracking mobility accommodation requirements
- Monitoring signal timing adjustments and safety compliance
- Recording pedestrian safety metrics and incidents

## Features

### Core Functionality
- **Crosswalk Registration**: Register new crosswalks with physical dimensions and characteristics
- **Signal Timing Calculation**: Calculate minimum crossing times based on crosswalk distance
- **Mobility Accommodation**: Support extended timing for mobility-impaired pedestrians
- **Signal Adjustment**: Update and modify signal timing parameters
- **Safety Compliance**: Track compliance with pedestrian safety standards
- **Incident Recording**: Document pedestrian-related incidents at crosswalks

### Technical Features
- Decentralized crosswalk data management
- Automated timing calculations
- Audit trail for all timing modifications
- Permission-based access control
- Comprehensive safety metrics tracking

## Smart Contract Architecture

### Data Structures

**Crosswalk Registry**
- Crosswalk ID (unique identifier)
- Location description
- Crossing distance (feet)
- Number of lanes
- Base signal timing (seconds)
- Mobility accommodation flag
- Extended timing value
- Registration timestamp
- Last updated timestamp

**Signal Timing Records**
- Timing adjustment history
- Safety compliance status
- Pedestrian volume estimates
- Incident counts

### Key Functions

**Administrative Functions**
- `register-crosswalk`: Register new crosswalk with initial parameters
- `update-signal-timing`: Modify signal timing for existing crosswalk
- `enable-mobility-accommodation`: Enable extended timing for mobility needs
- `update-crosswalk-configuration`: Update physical crosswalk parameters

**Calculation Functions**
- `calculate-minimum-crossing-time`: Compute minimum safe crossing time
- `calculate-clearance-interval`: Determine required clearance interval
- `assess-timing-adequacy`: Evaluate if current timing meets safety standards

**Query Functions**
- `get-crosswalk-details`: Retrieve complete crosswalk information
- `get-signal-timing`: Get current signal timing parameters
- `get-safety-compliance-status`: Check safety compliance
- `list-mobility-accommodated-crosswalks`: Get all crosswalks with extended timing

**Monitoring Functions**
- `record-pedestrian-incident`: Document safety incidents
- `update-pedestrian-volume`: Track pedestrian usage
- `generate-safety-report`: Create safety analysis report

## Usage Examples

### Registering a New Crosswalk

```clarity
(contract-call? .pedestrian-signal-timer register-crosswalk
    "Main St & 5th Ave"
    u60
    u4
    u25
    false
    u0)
```

### Calculating Minimum Crossing Time

```clarity
(contract-call? .pedestrian-signal-timer calculate-minimum-crossing-time u1)
```

### Enabling Mobility Accommodation

```clarity
(contract-call? .pedestrian-signal-timer enable-mobility-accommodation u1 u15)
```

## Safety Standards

The system implements standard traffic engineering guidelines:
- **Standard Walking Speed**: 3.5 feet per second
- **Reduced Walking Speed**: 2.8 feet per second (for mobility accommodation)
- **Clearance Interval**: Additional time for pedestrians already in crosswalk
- **Minimum Signal Duration**: Based on crossing distance and pedestrian characteristics

## Installation

### Prerequisites
- Clarinet installed ([Installation Guide](https://docs.hiro.so/clarinet/installation))
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone https://github.com/sulihaibrahim25/Municipal-crosswalk-pedestrian-signal-timing.git
cd Municipal-crosswalk-pedestrian-signal-timing
```

2. Run tests:
```bash
clarinet test
```

3. Check contract syntax:
```bash
clarinet check
```

4. Deploy to testnet:
```bash
clarinet deploy --testnet
```

## Development

### Project Structure
```
Municipal-crosswalk-pedestrian-signal-timing/
├── contracts/
│   └── pedestrian-signal-timer.clar
├── tests/
│   └── pedestrian-signal-timer.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests

```bash
clarinet test
```

### Local Development

```bash
clarinet console
```

## Security Considerations

- Only authorized traffic engineers can modify signal timing
- All timing adjustments are recorded with timestamps
- Minimum safety thresholds are enforced
- Audit trail maintained for all modifications
- Read-only functions for public transparency

## Compliance

This system supports compliance with:
- Manual on Uniform Traffic Control Devices (MUTCD)
- Americans with Disabilities Act (ADA) requirements
- Local municipal traffic regulations
- Pedestrian safety guidelines

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

MIT License - See LICENSE file for details

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Contact: sulihaibrahim25@gmail.com

## Roadmap

### Future Enhancements
- Integration with real-time traffic monitoring systems
- Machine learning for predictive timing adjustments
- Mobile app for pedestrian feedback
- Weather-based timing modifications
- Analytics dashboard for traffic engineers

## Acknowledgments

- Built with Clarity smart contract language
- Powered by Stacks blockchain
- Developed for municipal traffic engineering departments

---

**Version**: 1.0.0  
**Last Updated**: 2025-11-16  
**Status**: Active Development
