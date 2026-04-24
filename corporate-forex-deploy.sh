set -e
source scripts/script-utils.sh

dashboard="Forex Corporate"
environment="alpha"
domain="forex-corporate-dev.vegapay.tech"
build_env="alpha"
cloudfront_id="E1X8SLC4GSWB93"

# Command starts here

build() {
  pnpm exec nx reset
  rm -rf dist/
  echo_header red "Deleted old directory "
  echo_header blue "Creating new build  "
  pnpm exec nx run vega-client:build:"$build_env"
  echo_header green "Build complete "
}

deploy() {
  echo_header yellow "Deleting previous build from $dashboard"
  aws s3 rm s3://"$domain" --recursive
  echo_header green "Deleted previous build from  $dashboard s3"
  echo_header blue "Add new build files to $dashboard s3 "
  aws s3 cp --recursive dist/apps/vega-client s3://"$domain"
  echo_header green "Added new files to $dashboard s3 "
  echo_header blue "Invalidate $dashboard Cache "
  aws cloudfront create-invalidation --distribution-id $cloudfront_id --paths '/*'
  echo_header green "Successfully invalidated $dashboard cache "
  echo_header blue "Deployed $dashboard Dashboard to $environment successfully!"
}

# Main script
echo_header green "To which environment do you want to deploy?"
echo_option magenta "1" "Alpha"
echo_option blue "2" "Sandbox"
echo_option yellow "3" "Pre-Production"
echo_option red "4" "Production"

echo ""

# read -p "Enter your choice (1/2/3/4/5): " choice
read -p " ${MAGENTA_FG}>${RESET} ${CLEAR_LINE}${MAGENTA_BG} ${BOLD}VP ${RESET}  ${MAGENTA_FG}Enter your choice (1/2/3/4): ${RESET}" choice

case $choice in
1)
  environment="alpha"
  domain="forex-corporate-dev.vegapay.tech"
  build_env="alpha"
  cloudfront_id="E1X8SLC4GSWB93"
  ;;
2)
  environment="sandbox"
  domain="forex-corporate-sandbox.vegapay.tech"
  build_env="sandbox"
  cloudfront_id="E3UA9D1US8SFVC"
  echo_header red "Sandbox Env not configured for $dashboard!, exiting..."
  exit 1
  ;;
3)
  environment="pre production"
  domain="vegapay-preprod-corporate-cloudfront"
  build_env="pre_prod"
  cloudfront_id="E2B9I71A207ED0"
  echo_header red "Sandbox Env not configured for $dashboard!, exiting..."
  exit 1
  ;;
4)
  echo_header red "Production Env not configured for $dashboard!, exiting..."
  exit 1
  ;;
*)
  echo_header red "Invalid choice. Please enter a number between 1 and 4. Exiting."
  exit 1
  ;;
esac

echo_header blue "Deploying $dashboard to ${environment}..."
build
deploy
