#!/bin/sh

set -eu

migrations_dir="/docker-entrypoint-initdb.d"

for migration in "${migrations_dir}"/*/*.up.sql; do
	[ -f "${migration}" ] || continue
	printf 'Applying migration %s\n' "${migration}"
	psql \
		--set ON_ERROR_STOP=1 \
		--single-transaction \
		--username "${POSTGRES_USER}" \
		--dbname "${POSTGRES_DB}" \
		--file "${migration}"
done
