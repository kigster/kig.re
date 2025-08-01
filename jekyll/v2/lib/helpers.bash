#!/usr/bin/env bash
# vim: ft=bash
# shellcheck disable=SC2155,SC2015,SC2310

export lock_file=/tmp/jekyll-envrc


declare volta_installed >/dev/null
declare nodejs_installed >/dev/null
declare python_installed >/dev/null
declare pyenv_installed >/dev/null
declare ruby_installed >/dev/null

declare internet_available >/dev/null
declare package_installer >/dev/null

declare ruby_version >/dev/null
declare node_version >/dev/null
declare python_version >/dev/null

declare current_ruby_version >/dev/null
declare current_node_version >/dev/null
declare current_python_version >/dev/null

export txtblk='\e[0;30m' # Black - Regular
export txtred='\e[0;31m' # Red
export txtgrn='\e[0;32m' # Green
export txtylw='\e[0;33m' # Yellow
export txtblu='\e[0;34m' # Blue
export txtpur='\e[0;35m' # Purple
export txtcyn='\e[0;36m' # Cyan
export txtwht='\e[0;37m' # White

export OS=$(uname -s)

set +e # we'll handle errors manually

# ┌────────────────────────────────────────────────────────────────────────┐
# │ Validation functions                                                   │
# └────────────────────────────────────────────────────────────────────────┘

# @description fails if there is no internet
function validate-internet-connection() {
  if curl --retry 1 -I https://google.com >/dev/null 2>&1; then
    export internet_available=0
  else
    export internet_available=1
  fi

  return ${internet_available}
}

# @description Fails and exits if there is no internet
function check-internet-connection() {
  validate-internet-connection && return

  log.warn "WARNING: You appear to be offline, so we are skipping installation."
  return 1
}

# @description Detects if commands are existing and exports "<command>_installed=(1|0)"
function detect-installed() {
  local failed=0
  local script
  local command_status
  local version
  local color
  while :; do
    [[ -z $1 ]] && return ${failed}

    local program="$1"
    shift

    if command -v "${program}" >/dev/null 2>&1; then
      version="$(${program} --version | sed -E 's/^.* ([^0-9\.]) .*$//g')"
      script="export ${program}_installed=1; export ${program}_version_installed=\"${version}\";"
      command_status="detected"
      color="$txtgrn"
    else
      script="export ${program}_installed=0; unset current_${program}_version;"
      command_status="not detected or found"
      version="unknown"
      color="$txtred"
      failed=$((failed + 1))
    fi
    set +e
    eval "${script}"
    local code=$?
    ((code)) && {
      failed=$((failed + 1))
      log.error "Script failed to execute with exit code ${code}"
      log.error "Script Contents:"
      echo -e "${script}"
      echo
      return "${code}"
    }

    log.info "Required Executables: ${color}$program (${version}) was ${command_status}"
  done

  ((failed)) && {
    log.error "One or more executables is missing. "
    log.warn "Perhaps install it via brew or apt-get if you are on Linux?"
  }
  return $failed
}

# @description Validates that the version installed is the same as desired.
function validate-program-version() {
  local program="$1"
  local required_version="$2"
  local installed_version="$3"

  if [[ -n ${required_version} && -n ${installed_version} &&
    ${required_version} != "${installed_version}" ]]; then
    return 1
  else
    return 0
  fi
}

function reset-variables() {
  export volta_installed=0
  export nodejs_installed=0
  export python_installed=0
  export pyenv_installed=0
  export ruby_installed=0
}

function load-versions() {
  export node_version="$(tr -d '\n' <.nvmrc)"
  export ruby_version="$(tr -d '\n' <.ruby-version)"
  export python_version=$(tr -d '\n' <.pyenv)
}

function configure-installer() {
  if [[ "$OS" =~ Darwin ]]; then
    export package_installer='brew '
  else
    export package_installer='sudo apt-get '
  fi
}

function install-ruby() {
  local opt_dir=$(if [[ -d /opt/homebrew ]]; then echo /opt/homebrew; else echo /usr/local; fi)
  export RUBY_CONFIGURE_OPTS="--with-jemalloc --enable-yjit --with-opt-dir=${opt_dir}"

  log.info "System package installer  : ${package_installer}"
  log.info "Installing Ruby Version   : ${ruby_version}"
  log.info "RUBY_CONFIGURE_OPTS       : ${RUBY_CONFIGURE_OPTS}"

  command -V rbenv >/dev/null 2>&1 || ${package_installer} install rbenv ruby-build || true
  ${package_installer} upgrade rbenv ruby-build >/dev/null 2>&1 || true

  if rbenv versions | grep -q ${ruby_version}; then
    rbenv local "${ruby_version}"
  else
    log.info "Attempting an install Ruby ${ruby_version} via rbenv..."
    rbenv install -s -k ${ruby_version}
  fi
}

function setup-ruby() {
  command -v rbenv >/dev/null 2>&1 || install-ruby
  eval "$(rbenv init -)"
  detect-installed ruby

  if [[ -z ${ruby_version_installed} || ${ruby_version_installed} != "${ruby_version}" ]]; then
    log.info "We must install a proper Ruby version ${ruby_version}, please hold on..."
    install-ruby
    rbenv local "${ruby_version}"
    detect-installed ruby
    if is.set ruby_installed; then
      log.ok "Ruby ${ruby_version} has been successfully installed."
    fi
  else
    log.info "Ruby already installed, and is at version ${ruby_version}"
  fi
}

function setup-python() {
  # Python Setup
  command -v pyenv >/dev/null 2>&1 || ${package_installer} install pyenv
  detect-installed pyenv

  eval "$(pyenv init -)"
  pyenv install -s "${python_version}"
  pyenv local "${python_version}"
  export python_installed=1
}

function setup-nodejs() {
  if is.set nodejs_installed; then
    log.info "NOTE: yarn install already ran, skipping."
  else
    command -v volta >/dev/null && {
      if [[ $(volta list --format=plain 2>&1 | grep "runtime node" | awk '{print $2}') =~ ${node_version} ]]; then
        export nodejs_installed=1
      fi
      set -e
      volta pin "node@${node_version}"
      volta install "node@${node_version}"
      ((internet_available)) && {
        volta run npm install -g yarn
        volta pin yarn
      }
      # yarn install --immutable
      set +e
      export volta_installed=true
      # shellcheck disable=SC2155
      export PATH="$(dirname "$(volta which node)"):$PATH"
    } || {
      echo "Please install 'volta', eg brew install volta"
      exit 1
    }
  fi
}

# ┌────────────────────────────────────────────────────────────────────────┐
# │  Output Logging Functions                                              │
# └────────────────────────────────────────────────────────────────────────┘
log.arrows() {
  printf "❯❯❯ "
}

log.ts() {
  printf '%10.10s %10.10s' $(date '+%Y-%m-%d %T%p')
}

log.info() {
  local line="$*"
  printf "\e[7;34m %s | NOTICE  \e[0;34m ${line:0:100} \e[0m\n" "$(log.ts)"
}

log.question() {
  local line="$*"
  printf "\e[7;35m %s | INPUT   \e[0;35m ${line:0:100}\e[0m\e[1;33m " "$(log.ts)"
}

log.warn() {
  local line="$*"
  printf "\e[7;33m %s | WARNING \e[0;33m ${line:0:100} \e[0m\n" "$(log.ts)"
}

log.error() {
  local line="$*"
  printf "\e[7;31m %s | ERROR   \e[0;31m ${line:0:100} \e[0m\n" "$(log.ts)"
}

log.ok() {
  local line="$*"
  printf "\e[7;32m %s | SUCCESS \e[0;32m ${line:0:100} \e[0m\n" "$(log.ts)"
}

is.a-function() {
  if [[ -n $1 ]] && typeset -f "$1" >/dev/null 2>&1; then
    return 0
  else
    return 1
  fi
}

is.set() {
  local var="$1"
  [[ -n ${!var} && ${!var} == 1 ]]
}

is.already-running() {
  if [[ -f ${lock_file} ]] ; then
    log.error "Lock file found in [${lock_file}], so skipping envrc initialization."
    log.error "If no other process is running, remove this file by hand and retry."
    return 1
  fi

  touch "${lock_file}"
}

finished.running() {
  rm -f "${lock_file}"
}

# ┌────────────────────────────────────────────────────────────────────────┐
# │ Main Interface                                                         │
# └────────────────────────────────────────────────────────────────────────┘

# shellcheck disable=SC2155,SC2015,SC2310
# @description Main function that configures the environment
function prepare-environment() {
  configure-installer

  log.info "Checking internet connectivity..."
  if check-internet-connection; then
    log.info "[OK]   Internet Connected"
  else
    log.warn "[FAIL] Disconnected — some features may be offline."
    return 1
  fi

  reset-variables
  log.info "Checking installed tooling..."
  # shellcheck disable=SC2310
  if detect-installed volta pyenv; then
    log.info "[OK]   Volta & pyenv are installed."
  else
    log.warn "[FAIL] Volta & pyenv are not installed."
    return 1
  fi

  load-versions &&
    setup-python &&
    setup-nodejs &&
    setup-ruby && {
    log.ok "Environment is ready, run ./start to start the server."
  }

  finished.running
}

