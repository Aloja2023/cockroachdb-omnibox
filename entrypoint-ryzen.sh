#!/bin/bash
set -e

JOIN="tasks.${SELF}:26258"

for n in ${NEIGHBORS}; do
    JOIN="${JOIN},tasks.${n}:26258"
done

exec /cockroach/cockroach start \
    --certs-dir=/cockroach/certs \
    --listen-addr=:26258 \
    --sql-addr=:26257 \
    --http-addr=:8080 \
    --advertise-addr=tasks.${SELF}:26258 \
    --advertise-sql-addr=tasks.${SELF}:26257 \
    --join="${JOIN}" \
    --store=/data
