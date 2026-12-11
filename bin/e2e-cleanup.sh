#!/bin/bash
set -euo pipefail
IFS=$'\n\t'

###
# Delete the Pantheon site environment after the end-to-end test suite has run.
###

if [ -z "${TERMINUS_SITE:-}" ] || [ -z "${TERMINUS_ENV:-}" ]; then
	echo "TERMINUS_SITE and TERMINUS_ENV environment variables must be set"
	exit 1
fi

# Derived rather than passed in, so the check above covers every terminus call below.
SITE_ENV="${TERMINUS_SITE}.${TERMINUS_ENV}"
DASHBOARD_URL="https://dashboard.pantheon.io/site-redirect/${TERMINUS_SITE}/environment/${TERMINUS_ENV}/"

set -x

###
# Delete the environment used for this test run.
#
# Ask for the list of multidevs rather than probing this one environment: a failed
# probe could mean an auth or API error as easily as a missing environment, and
# treating that as "nothing to clean up" would leak the multidev silently.
###
if ! envs=$(terminus multidev:list "$TERMINUS_SITE" --format=list --field=id); then
	echo "::warning::Could not list multidevs for $TERMINUS_SITE, so $SITE_ENV was not cleaned up. Check the environment in the Pantheon dashboard: $DASHBOARD_URL"
	exit 0
fi

# A here-string, not a pipe: with pipefail, grep -q exiting on its first match can
# SIGPIPE the writer and make a successful match look like a failure.
if ! grep -qxF -- "$TERMINUS_ENV" <<< "$envs"; then
	echo "Environment $SITE_ENV does not exist; nothing to clean up."
	exit 0
fi

if ! terminus multidev:delete "$SITE_ENV" --delete-branch --yes; then
	echo "::warning::Failed to delete multidev $SITE_ENV. Check the environment in the Pantheon dashboard: $DASHBOARD_URL"
fi
