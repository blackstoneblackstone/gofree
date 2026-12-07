#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
npm run build
gcloud run deploy gofree \
  --source . \
  --project blackstone-516608 \
  --region asia-east1 \
  --allow-unauthenticated \
  --port 8080 \
  --memory 256Mi \
  --cpu 1 \
  --max-instances 3 \
  --quiet
