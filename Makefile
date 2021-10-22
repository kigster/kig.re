# vim: ft=make
# vim: ts=8
# vim: sw=8
#
# This Makefile is provided as a complement to the scripts in the ./bin folder.
#
# WARNING: remember to use actual tabs in this file, not spaces, otherwise 
# the Makefile will not be valid.

.PHONY: 	help code

CWD		:= $(shell pwd -P)
DIR		:= $(shell echo "$(CWD)/jekyll/v2")
BASHMATIC_HOME	:= $(shell if [[ -d ${HOME}/.bashmatic ]]; then echo ${HOME}/.bashmatic; else echo ${BASHMATIC_HOME}; fi)
PATH 		:= $(PATH):$(BIN_PATH)
RUBY_VERSION    := $(shell if [[ -f jekyll/v2/.ruby-version ]] ; then cat jekyll/v2/.ruby-version | tr -d "\n"; else echo "3.0.2"; fi)

red		:= \033[0;31m
yellow		:= \033[0;33m
blue 		:= \033[0;34m
green		:= \033[0;35m
clear		:= \033[0m

help:		## Prints help message auto-generated from the comments.
		@grep -E '^[a-zA-Z_-]+:.*?##.*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?##"}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' 

code: 		## Opens the project in VSCode
		brew install rbenv ruby-build || brew upgrade rbenv ruby-build || true; 
		cd $(DIR) && rbenv install -s $(RUBY_VERSION); 
		cd $(DIR) && bundle check || bundle install --jobs 20 
		cd $(DIR) && command -v code >/dev/null || brew install cask vscode 
		cd $(DIR) && command -v code >/dev/null && code . || true
		cd $(DIR) && bundle exec rake 

deploy:		## Deploys the current master branch to production
		cd $(DIR) && ../bin/deploy
