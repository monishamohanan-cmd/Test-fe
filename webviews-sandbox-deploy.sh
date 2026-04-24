set -e
source scripts/script-utils.sh
source .env.local

echo_header green "***** deploying $AWS_DOMAIN $S3_FOLDER_PATH *****"

# Command starts here

pnpm exec nx reset
echo_header red "***** Deleted old directory *****"
rm -rf dist/

echo_header red "***** Creating new build  *****"
pnpm exec nx run vega-webviews:build:sandbox --base="/$S3_FOLDER_PATH/"
echo_header green "***** Build complete *****"

echo_header red "***** Deleting previous build from client ***** "
aws s3 rm s3://"$AWS_DOMAIN/$S3_FOLDER_PATH"--recursive
echo_header green "***** Deleted previous build from  client s3 *****"

echo_header blue "***** Add new build files to client s3 *****"
aws s3 cp --recursive dist/apps/vega-webviews s3://"$AWS_DOMAIN/$S3_FOLDER_PATH"
echo_header green "***** Added new files to sandbox s3 *****"

echo_header blue "***** Invalidate cloudfront Cache *****"
aws cloudfront create-invalidation --distribution-id "$AWS_CLOUDFRONT" --paths "/$S3_FOLDER_PATH/*"
echo_header green "***** Successfully invalidated old cache *****"
echo_header blue "***** Deployed webpage view to sandbox successfully!*****"
