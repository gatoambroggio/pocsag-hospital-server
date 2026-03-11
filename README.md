# POCSAG Hospital Server

Professional POCSAG paging system with SDR transmitters, NOC dashboard and PBX integration.

Features:

- POCSAG encoder
- SDR transmitter support
- cluster transmitters
- hospital priority queues
- NOC dashboard
- pager simulator
- API
- FreePBX integration

## Requirements

Ubuntu Server 22.04

## Install

sudo bash install/install.sh

## Dashboard

http://SERVER:8080

## Architecture

Paging Core → SDR Encoder → Transmitter → Pager

## Hardware

RTL-SDR
HackRF
VHF/UHF transmitters

## License

MIT
