#!/bin/bash
set -e

FORCE=false
SKIP_IMAGES=false
for arg in "$@"; do
  case "$arg" in
    --force)
      FORCE=true
      ;;
    --skip-images)
      SKIP_IMAGES=true
      ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: $0 [--force] [--skip-images]" >&2
      exit 1
      ;;
  esac
done

if [ "$SKIP_IMAGES" = true ] && [ "$FORCE" != true ]; then
  echo "Note: --skip-images only changes behavior together with --force; ignoring it." >&2
  SKIP_IMAGES=false
fi

hugo

if [ "$FORCE" = true ]; then
  if [ "$SKIP_IMAGES" = true ]; then
    echo "Force mode: re-uploading every file regardless of size, except images"
    aws s3 cp public/ s3://sv-new-horizon --recursive \
      --exclude "*.jpg" --exclude "*.JPG" \
      --exclude "*.jpeg" --exclude "*.JPEG" \
      --exclude "*.png" --exclude "*.PNG" \
      --exclude "*.gif" --exclude "*.GIF" \
      --exclude "*.webp" --exclude "*.WEBP" \
      --exclude "*.svg" --exclude "*.SVG" \
      --exclude "*.ico"
  else
    echo "Force mode: re-uploading every file regardless of size"
    aws s3 cp public/ s3://sv-new-horizon --recursive
  fi
fi

aws s3 sync public/ s3://sv-new-horizon --delete --size-only
aws cloudfront create-invalidation --distribution-id E35L31NHLTJX3U --paths "/*"
