# vim: tabstop=8
# vim: shiftwidth=8
# vim: noexpandtab

# grep '^[a-z\-]*:' Makefile | cut -d: -f 1 | tr '\n' ' '
.PHONY:	 help install fonts-setup fonts-clean update-changelog update-functions update-usage update-readme regenerate-readme reduce-size-readme open-readme git-add update setup test docker-build docker-run docker-run-bash docker-run-zsh docker-run-fish file-stats-git file-stats-local shell-files release tag

red             		:= \033[0;31m
bold             		:= \033[1;45m
yellow          		:= \033[0;33m
blue            		:= \033[0;34m
green           		:= \033[0;35m
clear           		:= \033[0m

RUBY_VERSION    		:= $(cat .ruby-version)
OS	 		 	:= $(shell uname -s | tr '[:upper:]' '[:lower:]')

# see: https://stackoverflow.com/questions/18136918/how-to-get-current-relative-directory-of-your-makefile/18137056#18137056
SCREEN_WIDTH			:= 100
MAKEFILE_PATH 			:= $(abspath $(lastword $(MAKEFILE_LIST)))
CURRENT_DIR			:= $(notdir $(patsubst %/,%,$(dir $(MAKEFILE_PATH))))
DIR				:= $(shell pwd -P)
INSTALLER			:= $(shell /bin/bash -c "if [[ `uname -s` =~ Darwin ]]; then echo 'brew '; else echo 'sudo apt-get '; fi")
RUBY_VERSION			:= $(shell cat jekyll/v2/.ruby-version | tr -d '\n')

help:	   			## Prints help message auto-generated from the comments
				@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

ruby:		## Installs the correct version of Ruby using rbenv and ruby-build
		$(INSTALLER) install rbenv ruby-build || $(INSTALLER) upgrade rbenv ruby-build || true
		cd jekyll/v2 && rbenv install -s $(RUBY_VERSION); cd -
		"

bundle: 	ruby ## Installs Ruby, bundle and opens the project in VSCode
		echo "installer: $(INSTALLER)"
		echo "dir: $(DIR)"
		cd $(DIR) && bundle check || bundle install --jobs 20 
		cd $(DIR) && bundle exec rake 
		cd $(DIR) && command -v code >/dev/null || brew install cask vscode 
		cd $(DIR) && command -v code >/dev/null && code . || true

deploy:		## Deploys the current master branch to production
		cd $(DIR) && ../bin/deploy
		@bash -c " \
			source ~/.bashmatic/init; \
			run \" source $(HOME)/.bashatic/init\" ; \
			run \" cd jekyll/v2 && bundle check && bundle install --jobs 20 \"; \
			run \" cd jekyll/v2 && command -v code >/dev/null || $(INSTALLER) install cask vscode\" ; \
			run \" cd jekyll/v2 && command -v code >/dev/null && code . || true \" \
		"

start:	 	code ## starts the website locally on a non-standard port		
		@bash -c "cd jekyll/v2 && bundle exec rake serve"


cap-deploy:	ruby code ## deploy the latest version to production
		@echo "Starting the deployment..."
		@bash -c " \
			source $(BASHMATIC_HOME:~/.bashmatic)/init.sh; \
			bundle install; \
			bundle exec cap exec production status \
		"
	

		
