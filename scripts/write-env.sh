#!/usr/bin/env bash
# Writes .env from Vercel (or CI) environment variables for flutter_dotenv.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT/.env"

required_vars=(
  TMDB_API_KEY
  SUPABASE_URL
  SUPABASE_ANON_KEY
)

missing=0
for var in "${required_vars[@]}"; do
  if [[ -z "${!var:-}" ]]; then
    echo "ERROR: Missing required environment variable: $var" >&2
    missing=1
  fi
done
if [[ "$missing" -ne 0 ]]; then
  exit 1
fi

cat > "$ENV_FILE" <<EOF
TMDB_API_KEY=${TMDB_API_KEY}
TMDB_BASE_URL=${TMDB_BASE_URL:-https://api.themoviedb.org/3}
TMDB_IMAGE_BASE_URL=${TMDB_IMAGE_BASE_URL:-https://image.tmdb.org/t/p}
SUPABASE_URL=${SUPABASE_URL}
SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}
POSTHOG_API_KEY=${POSTHOG_API_KEY:-}
POSTHOG_HOST=${POSTHOG_HOST:-https://us.i.posthog.com}
APP_VERSION=${APP_VERSION:-1.0.0}
EOF

echo "Wrote $ENV_FILE from environment variables."
