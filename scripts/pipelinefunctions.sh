set -euo pipefail

if echo "$CI_PROJECT_NAMESPACE" | grep -Eq "^appian/prod"; then
  export FORK=prod
else
  export FORK=dev
fi

export STRATUS_PATH="/usr/local/bin/stratus"
export CI_PATH="/usr/local/bin/ci"

download_stratus_cli() {
  STRATUS_PATH=$1
  if [ ! -f $STRATUS_PATH ]; then
    curl -Ss --fail --header "Private-Token: $SA_APPIAN_GUEST_ACCESS_TOKEN" "$STRATUS_CLI_LINUX_DOWNLOAD_URL" -o $STRATUS_PATH && chmod 755 $STRATUS_PATH
  fi
}

download_ci_cli() {
  CI_PATH=$1
  if [ ! -f $CI_PATH ]; then
    curl -Ss --fail --header "Private-Token: $SA_APPIAN_GUEST_ACCESS_TOKEN" "$CI_CLI_LINUX_DOWNLOAD_URL" -o $CI_PATH && chmod 755 $CI_PATH
  fi
}

setup_gradle() {
  download_stratus_cli $STRATUS_PATH
  download_ci_cli $CI_PATH
  eval $(stratus login)
  ARTIFACTORY_SERVICE_ACCOUNT=$($CI_PATH artifactory user)
  ARTIFACTORY_API_KEY=$($CI_PATH artifactory token)
  export GRADLE_USER_HOME=$CI_PROJECT_DIR/.gradle
  if [ ! -d "$GRADLE_USER_HOME" ]; then
    mkdir $GRADLE_USER_HOME
  fi
  cat > "$GRADLE_USER_HOME/gradle.properties" <<EOL
appianArtifactsUsername: $ARTIFACTORY_SERVICE_ACCOUNT
appianArtifactsApiKey: $ARTIFACTORY_API_KEY
EOL
}
