set -e
source scripts/script-utils.sh

dashboard="ccms"
environment="alpha"
domain="dev.vegapay.tech"
build_env="alpha"
cloudfront_id="E2WYEFIZCDST0E"

# Command starts here

build() {
  echo_header blue "Initiating build... "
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
  printf "q" | aws cloudfront create-invalidation --distribution-id $cloudfront_id --paths '/*'
  echo_header green "Successfully invalidated $dashboard cache "
  echo_header blue "Deployed $dashboard Dashboard to $environment successfully!"
}

deploy_all() {
  echo ""
  build
  for vdom in "client" "back-office" "simulator"; do
    dashboard=$vdom
    get_domain
    get_cloudfront
    echo_header green "Deploying $domain to $environment"
    echo ""
    deploy
  done
}

# get_domain() {
#   domain=$(cat ccms-meta.json | jq -r --arg d "$dashboard" --arg e "$environment" '.[$d].[$e].domain')
# }
# get_cloudfront() {
#   cloudfront_id=$(cat ccms-meta.json | jq -r --arg d "$dashboard" --arg e "$environment" '.[$d].[$e].cloudfront')
# }

get_domain() {
  domain=$(cat ccms-meta.json | jq -r --arg d "$dashboard" --arg e "$environment" '.[$d][$e].domain')
}
get_cloudfront() {
  cloudfront_id=$(cat ccms-meta.json | jq -r --arg d "$dashboard" --arg e "$environment" '.[$d][$e].cloudfront')
}

# Main script
echo_header green "To which environment do you want to deploy?"
echo_option magenta "1" "Alpha"
echo_option blue "2" "Sandbox"
echo_option yellow "3" "Production"
echo_option red "4" "Unity (Prod)"
echo_option white "5" "Pre Prod"
echo_option white "6" "Unity Pre Prod"
echo_option green "7" "Staging"

echo ""

read -p " ${MAGENTA_FG}>${RESET} ${CLEAR_LINE}${MAGENTA_BG} ${BOLD}VP ${RESET}  ${MAGENTA_FG}Enter your choice (1/2/3/4): ${RESET}" choice

case $choice in
1)
  environment="alpha"
  build_env="alpha"
  ;;
2)
  environment="sandbox"
  build_env="sandbox"
  ;;
3)
  environment="production"
  build_env="production"
  ;;
4)
  environment="unity"
  build_env="unity"
  ;;
5)
  environment="pre_prod"
  build_env="pre_prod"
  ;;
6)
  environment="unity_pre_prod"
  build_env="unity_pre_prod"
  ;;
7)
  environment="staging"
  build_env="staging"
  ;;
*)
  echo_header red "Invalid choice. Please enter a number between 1 and 7. Exiting."
  exit 1
  ;;
esac
echo ""

echo_header green "Which dashboard do you want to deploy?"
echo_option magenta "1" "Client"
echo_option blue "2" "Back-office"
echo_option yellow "3" "Simulator"
echo_option blue "4" "Program"
echo_option red "5" "All (Excluding Program)"

echo ""

if [[ "$environment" != "alpha" ]]; then

  read -p " ${MAGENTA_FG}>${RESET} ${CLEAR_LINE}${MAGENTA_BG} ${BOLD}VP ${RESET}  ${MAGENTA_FG}Enter your choice (1/2/3/4/5): ${RESET}" choice

  case $choice in
  1)
    dashboard="client"
    ;;
  2)
    dashboard="back-office"
    ;;
  3)
    dashboard="simulator"
    ;;
  4)
    dashboard="program"
    ;;
  5)
    deploy_all
    exit 0
    ;;
  *)
    echo "Invalid choice. Please enter a number between 1 and 5."
    ;;
  esac
else
  echo_header blue "Deploying $dashboard to $environment..."
  echo ""
  dashboard="client"
  get_domain
  get_cloudfront
  build
  deploy
  exit 0

fi

get_domain
get_cloudfront

if [[ "$domain" == "null" ]]; then
  echo_header red "Config not found for selected options. Exiting."
  exit 0
else
  echo_header blue "Deploying $dashboard to $environment..."
  echo ""

fi
build
deploy
