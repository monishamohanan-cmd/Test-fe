set -e
source scripts/script-utils.sh

dashboard="capri"
environment="alpha"
domain="capri-dev.vegapay.tech"
build_env="alpha"
cloudfront_id="E2O4B02CLFOU58"

# Command starts here

build() {
  pnpm exec nx reset
  rm -rf dist/
  echo_header red "Deleted old directory "
  echo_header blue "Creating new build  "
  pnpm exec nx run capri-bo:build:"$build_env"
  echo_header green "Build complete "
}

deploy() {
  echo_header yellow "Deleting previous build from $dashboard"
  aws s3 rm s3://"$domain" --recursive
  echo_header green "Deleted previous build from  $dashboard s3"
  echo_header blue "Add new build files to $dashboard s3 "
  aws s3 cp --recursive dist/apps/capri-bo s3://"$domain"
  echo_header green "Added new files to $dashboard s3 "
  echo_header blue "Invalidate $dashboard Cache "
  aws cloudfront create-invalidation --distribution-id $cloudfront_id --paths '/*'
  echo_header green "Successfully invalidated $dashboard cache "
  echo_header blue "Deployed Capri Colending Dashboard to $environment successfully!"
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
  domain="capri-dev.vegapay.tech"
  build_env="alpha"
  cloudfront_id="E2O4B02CLFOU58"
  ;;
2)
  environment="sandbox"
  domain="capri-sandbox.vegapay.tech"
  build_env="sandbox"
  cloudfront_id="E34I59RE3YZL5T"
  ;;
3)
  environment="pre production"
  domain="vegapay-preprod-capri-cloudfront"
  build_env="pre_prod"
  cloudfront_id="E1PQ96CM1OWRAI"
  ;;
4)
  environment="production"
  domain="capri.vegapay.tech"
  build_env="production"
  cloudfront_id="E26L0U5BHJZMBG"
  ;;
*)
  echo_header red "Invalid choice. Please enter a number between 1 and 4. Exiting."
  exit 1
  ;;
esac

echo_header blue "Deploying capri colending to ${environment}..."
build
deploy
