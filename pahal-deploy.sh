set -e
source scripts/script-utils.sh

dashboard="Pahal LOS"
environment="alpha"
domain="vegapay-sandbox-pahal-cloudfront" # TODO To be changed
build_env="alpha"
cloudfront_id="E33L9XDFAOY1PL" # TODO To be changed

# Command starts here

build() {
  pnpm exec nx reset
  rm -rf dist/
  echo_header red "Deleted old directory "
  echo_header blue "Creating new build  "
  pnpm exec nx run pahal-los:build:"$build_env"
  echo_header green "Build complete "
}

deploy() {
  echo_header yellow "Deleting previous build from $dashboard"
  aws s3 rm s3://"$domain" --recursive
  echo_header green "Deleted previous build from  $dashboard s3"
  echo_header blue "Add new build files to $dashboard s3 "
  aws s3 cp --recursive dist/apps/pahal-los s3://"$domain"
  echo_header green "Added new files to $dashboard s3 "
  echo_header blue "Invalidate $dashboard Cache "
  aws cloudfront create-invalidation --distribution-id $cloudfront_id --paths '/*'
  echo_header green "Successfully invalidated $dashboard cache "
  echo_header blue "Deployed $dashboard Dashboard to $environment successfully!"
}

# Main script
echo_header green "To which environment do you want to deploy?"
echo_option blue "1" "Sandbox"
echo_option green "2" "UAT"
echo_option yellow "3" "Production"

echo ""

# read -p "Enter your choice (1/2/3/4/5): " choice
read -p " ${MAGENTA_FG}>${RESET} ${CLEAR_LINE}${MAGENTA_BG} ${BOLD}VP ${RESET}  ${MAGENTA_FG}Enter your choice (1, 2, 3): ${RESET}" choice

case $choice in
1)
  environment="sandbox"
  domain="vegapay-sandbox-pahal-cloudfront" 
  build_env="sandbox"
  cloudfront_id="E33L9XDFAOY1PL" 
  ;;
2)
  environment="pre_prod"
  domain="vegapay-uat-pahal-cloudfront" 
  build_env="pre_prod"
  cloudfront_id="E3200X99EFIDQ6" 
  ;;
3)
  environment="production"
  domain="vegapay-production-pahal-cloudfront" 
  build_env="production"
  cloudfront_id="EED5NFO8RVFZQ" 
  ;;
*)
  echo_header red "Invalid choice. Please enter a number between 1 and 3. Exiting."
  exit 1
  ;;
esac

echo_header blue "Deploying $dashboard to ${environment}..."
build
deploy
