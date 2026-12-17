# Ryzen HAProxy Dynamic DNS Recovery

## Project

CS371 - Private Distributed Database Cloud

Contributors: Bayron Arevalo Loja and Justin O'Brien

Validation date: December 17, 2026

Status: Isolated laboratory validation completed.
Production deployment pending.

## Problem

The original HAProxy implementation resolved CockroachDB
backend hostnames during startup without configuring
runtime DNS resolution.

When Docker Swarm replaced a CockroachDB task and assigned
a different IP address, HAProxy could retain the previous
address and exclude an otherwise healthy database node.

This behavior was confirmed on December 16, 2026,
when the Milkyway backend returned to service but HAProxy
continued using its previous overlay IP address.

The original startup script also waited indefinitely
for every configured backend hostname to resolve.

## Implementation

The Ryzen-specific implementation introduces:

- Docker embedded DNS resolver at 127.0.0.11:53.
- Runtime backend hostname resolution.
- IPv4 address preference.
- Startup with temporarily unresolved backend hostnames.
- Automatic backend recovery after DNS changes.
- Native HAProxy configuration validation before startup.
- Support for numbered nodes and complete service names.
- Preservation of primary and backup server definitions.

Modified file:

- Dockerfile.haproxy.ryzen

New file:

- haproxy-run-ryzen.bash

The original Dockerfile.haproxy and haproxy-run.bash
remain unchanged.

The CockroachDB deployment configuration is unchanged.

## Laboratory Validation

Testing used HAProxy 3.2 and mock TCP backends on an
isolated internal Docker bridge network.

Both listener ports were tested:

- CockroachDB SQL: 26257
- CockroachDB console: 8080

| Scenario | Successful connections |
|---|---:|
| Initial load balancing | 18/18 |
| Backend IP replacement | 18/18 |
| Backend unavailable | 12/12 |
| Backend restoration | 18/18 |
| Startup with missing backend | 12/12 |
| Recovery across two HAProxy instances | 36/36 |
| Total | 114/114 |

Additional verification:

- Native HAProxy configuration validation passed.
- Primary and backup hostname generation passed.
- Automatic DNS-related maintenance mode verified.
- Automatic removal from maintenance mode verified.
- Both HAProxy instances recovered without restarting.
- Source and tested image script checksums matched.
- Production services remained at 5/5 replicas.

## Tested Image

Local image tag:

haproxy-ryzen:dns-fix-test

Image ID:

sha256:bc0f99c810d498e786d1c0c821f0e39f71f76915512883a9cdb08a941d8252e4

Tested script SHA-256:

fe43cf3a0f6faa89cb6b0c63eb84d3b0d7e5807963d4d29663b4a63416739513

## Evidence

Local evidence directory on Milkalmond:

~/cs371-test-evidence/haproxy-dns-20261217/

All 15 evidence files passed SHA-256 verification.

Temporary test containers and the isolated network
were removed after evidence preservation.

The tested image was retained locally.

## Remaining Limitations

- Actual Docker Swarm overlay DNS recovery with the
  corrected image has not been tested.
- Mock TCP connections do not validate SQL transactions.
- Backup configuration generation was tested, but live
  backup failover was not tested.
- Continuous availability during the failure detection
  interval has not been established.
- A clean uncached image build remains unverified.
- External DNS resolution from Docker bridge containers
  requires separate investigation.
- JSON input does not undergo comprehensive schema
  validation and node identifiers must be strings.

## Deployment Status

The corrected image has not been deployed to production
or pushed to the private Docker registry.

Production deployment requires a separate controlled
validation and rollback procedure.

This change does not expand the CockroachDB cluster,
modify GlusterFS storage, migrate the Docker registry,
or change Docker Swarm manager membership.
