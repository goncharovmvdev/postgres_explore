#!/bin/sh
# Allow the replica to connect for streaming replication.
set -e
echo "host replication all all scram-sha-256" >> "$PGDATA/pg_hba.conf"
