set -e
source scripts/script-utils.sh

dashboard="Forex Customer"
environment="alpha"
domain="forex-customer-dev.vegapay.tech"
build_env="alpha"
cloudfront_id="E30DY0QL35W923"

# Command starts here

build() {
  pnpm exec nx reset
  rm -rf dist/
  echo_header red "Deleted old directory "
  echo_header blue "Creating new build  "
  pnpm exec nx run ebix-customer:build:"$build_env"
  echo_header green "Build complete "
}

deploy() {
  echo_header yellow "Deleting previous build from $dashboard"
  aws s3 rm s3://"$domain" --recursive
  echo_header green "Deleted previous build from  $dashboard s3"
  echo_header blue "Add new build files to $dashboard s3 "
  aws s3 cp --recursive dist/apps/ebix-customer s3://"$domain"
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
echo_option green "5" "Staging"
echo ""

# read -p "Enter your choice (1/2/3/4/5): " choice
read -p " ${MAGENTA_FG}>${RESET} ${CLEAR_LINE}${MAGENTA_BG} ${BOLD}VP ${RESET}  ${MAGENTA_FG}Enter your choice (1/2/3/4/5): ${RESET}" choice

case $choice in
1)
  environment="alpha"
  domain="forex-customer-dev.vegapay.tech"
  build_env="alpha"
  cloudfront_id="E30DY0QL35W923"
  ;;
2)
  environment="sandbox"
  domain="forex-customer-sandbox.vegapay.tech"
  build_env="sandbox"
  cloudfront_id="E3UA9D1US8SFVC"
  ;;
3)
  environment="pre production"
  domain="vegapay-preprod-forex-customer-cloudfront"
  build_env="pre_prod"
  cloudfront_id="E22NT5RF8M9JC1"
  ;;
4)
  environment="production"
  domain="forex.customer.vegapay.tech"
  build_env="production"
  cloudfront_id="E1OJOJAJ7UIH0S"
  ;;
5)
  environment="staging"
  domain="vegapay-stage-forex-customer-cloudfront"
  build_env="staging"
  cloudfront_id="EXLP3F5DS04WM"
  ;;
*)
  echo_header red "Invalid choice. Please enter a number between 1 and 5. Exiting."
  exit 1
  ;;
esac

echo_header blue "Deploying $dashboard to ${environment}..."
build
deploy
