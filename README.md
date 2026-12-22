# Securing Alia Lab: a network assessment case study

A hands-on vulnerability assessment of a small fictional company network: find the
weaknesses, prove them, fix them, and test again.

> Alia Lab is a **fictional** company. Every name, password, key and
> record in this repository is fake. The configuration is weak on purpose, so
> never use it on a real system.

## Results

A full vulnerability assessment of the lab from the point of view of an ordinary
office machine. 12 weaknesses were found, proven, fixed, and re-tested.

| Severity | Before | After the fixes |
|----------|:------:|:---------------:|
| Critical | 3 | 0 |
| High     | 4 | 0 |
| Medium   | 4 | 0 |
| Low      | 1 | 0 |

Each weakness was confirmed by hand, scored with CVSS 3.1, fixed, and verified
twice: once before the network was segmented (to prove every service is secure
on its own), and once after (to prove the servers are isolated as well).

Full report: see `report/` (findings, evidence and fixes).

## Screenshots

**1. Discovery.** A scan from the office computer finds every server on the flat
network.

![Nmap scan listing 8 hosts on the lab network](docs/screenshots/01-network-discovery.png)

**2. Before the fixes (N-01).** The database returns its customer table without
asking for a password. The records are sample data.

![Customer table read from the database without a password](docs/screenshots/02-N01-before.png)

**3. After the fixes.** The final check from the same office computer finds
nothing open: 6 weaknesses are fixed, and the services behind the other 6 can no
longer be reached from there. This run used a newly created certificate.

![Final check result: 0 open, 6 fixed, 6 blocked, of 12](docs/screenshots/03-final-check.png)

## The network

| Server  | Address     | Service              |
|---------|-------------|----------------------|
| web     | 10.10.10.10 | Company website      |
| files   | 10.10.10.20 | File server          |
| db      | 10.10.10.30 | Customer database    |
| cache   | 10.10.10.40 | Website sessions     |
| admin   | 10.10.10.50 | IT admin server      |
| monitor | 10.10.10.60 | Monitoring agent     |

All scans run from `assessor` (10.10.10.5), which plays the part of an ordinary
office computer. The network has no internet access and publishes no ports.

### Segmented design in Packet Tracer

![Alia Lab segmented network design](docs/network/alia-lab-packet-tracer.png)

After the fixes, the network is split into three zones: office, servers and
management. `docs/network/alia-lab.pkt` models this design in Cisco Packet
Tracer 9.0.1 with one router, one switch and three VLANs. In ping tests from
`assessor`, all six servers answered before the access rules were added.
Afterwards `db`, `cache`, `admin` and `monitor` were blocked, while `web` still
answered. The model shows the design only. The weaknesses are tested in the
Docker lab.

## Run it

Needs Docker with Compose.

```
docker compose up -d --build
docker compose exec assessor bash
check
```

`check` lists which of the 12 weaknesses are still open. It tracks progress and
does not replace the assessment.

Stop and remove the lab with `docker compose down -v`.

## Folders

| Path | Content |
|------|---------|
| `compose.yaml`, `config/` | The network and its settings. Fixes are made here. |
| `evidence/` | Saved output of each test |
| `report/` | Report template and a sample report |
| `solution/` | Reference solution |
| `GUIDE.ar.html` | Step-by-step guide in Arabic |

To run the reference solution instead of your own files:

```
docker compose down -v
docker compose --project-directory . -f solution/compose.yaml up -d --build
```

The solution keeps the expired certificate, because each person creates their
own (see N-10 in the guide).

## Note

This is a personal training project built around a fictional company. The lab is
deliberately insecure for learning only.
