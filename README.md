# Securing Nilora Trading: a network assessment case study

A hands-on vulnerability assessment of a small company network: find the
weaknesses, prove them, fix them, and test again.

> Nilora Trading is a **fictional** company. Every name, password, key and
> record in this repository is fake. The configuration is weak on purpose, so
> never use it on a real system.

## Results

| Severity | Before | After the fixes |
|----------|:------:|:---------------:|
| Critical | _fill in_ | _fill in_ |
| High     | _fill in_ | _fill in_ |
| Medium   | _fill in_ | _fill in_ |
| Low      | _fill in_ | _fill in_ |

Full report: _add a link to your PDF report here_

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

## Credits

The lab environment, guide and templates were built with help from Claude.
