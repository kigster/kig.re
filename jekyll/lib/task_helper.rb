# frozen_string_literal: true
# vim: ft=ruby 

require 'colored2'
require 'childprocess'
require 'forwardable'
require 'etc'

require_relative 'task_helper/executable'
require_relative 'task_helper/runner'
require_relative 'ui_widgets'
require_relative 'logger_colors'

module TaskHelper
  include UIWidgets

  DEFAULT_NODE_VERSION = "v15.5.1"

  logger       = Logger.new($stdout)
  logger.level = Logger::INFO

  ChildProcess.logger = logger

  BEFORE = {
    "Linux" => [ 
      'curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | sudo apt-key add -',
      'echo "deb https://dl.yarnpkg.com/debian/ stable main" | sudo tee /etc/apt/sources.list.d/yarn.list',
      'sudo apt update -yqq',
      'sudo apt install -yqq python nodejs gulp'
    ],
    "Darwin" => [ 
      'command -v brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"',
      'brew install --cask gulp',
      'rbenv install -s $(cat .ruby-version)',
      'gem install bundler -N',
      'bundle check || bundle install -J 20'
    ]
  }

  INSTALL = {
    "Linux" => 'sudo apt-get update -yqq; sudo apt-get -yqq install ',
    "Darwin" => 'brew install '
  }

  UPGRADE = {
    "Linux" => 'sudo apt-get -yqq upgrade ',
    "Darwin" => 'brew upgrade '
  }

  class << self
    def watch
      Runner.new(
        JEKYLL_WATCH_COMMAND.dup,
        GULP_WATCH_COMMAND.dup,
      ).parallel
    end
  end

  def osname
    @osname ||= Etc.uname[:sysname]
  end

  def install(package)
    @install ||= INSTALL[osname]
    sh("#{@install} #{package}")
  end

  def upgrade(package)
    @upgrade ||= UPGRADE[osname]
    sh("#{@upgrade} #{package}")
  end

  def osx?
    osname == "Darwin"
  end

  def have_command?(command)
    result=`bash -c "source ~/.bash_profile; command -v #{command} 2>/dev/null"`
    result != ''
  end

  def install_nodejs_dependencies(node_version: DEFAULT_NODE_VERSION)
    BEFORE[osname].each do |command|
      sh command
    end

    if osx?
      brew = `which brew`.chomp
      if brew.nil? || !brew.end_with?('brew')
        raise "This task requires HomeBrew to be installed. 'which brew' returned #{brew}"
      end
    end
    
    sh 'bash -c "source ~/.nvm/nvm.sh; nvm use"' if File.exist?(Dir.home + '/.nvm/nvm.sh')

    install 'nodejs' unless have_command? 'node' 
    upgrade 'nodejs'

    install 'yarn' unless have_command? 'yarn'
    upgrade 'yarn'

    install 'gulp' unless have_command? 'gulp'
    upgrade 'gulp'

    sh 'yarn global add gulp-cli'
    sh 'yarn global add prettier'

    sh 'yarn install'
    sh 'yarn build'
  end

  def generate_new_post(args)
    title = args[:title]
    if title.nil?
      err = "Error: #{'title is required.'.red}\n" \
        "Usage: #{'rake \'jekyll:new[My Fancy New Title]\''.bold.green}"
      raise err
    end
    file_title = title.gsub(/ /, '_').gsub(/[^a-zA-Z0-9\-_]/, '').downcase
    filename   = "_posts/#{Time.now.strftime('%Y-%m-%d')}-#{file_title}.md"
    b          = binding
    info "Generating your new blog post!\n"
    info 'Filename: ' + filename.to_s.bold.green
    info 'Title:    ' + "'#{title}'".bold.green
    File.open(filename.to_s, 'w') do |f|
      f.info(NEW_BLOG_TEMPLATE[].result(b))
    end
  end

  def rake_output_message(message)
    info("\n❯ " + message.bold.yellow)
  end

  def sh(*args)
    super(*args, verbose: true)
  end

  def header(title)
    info(title)
  end

  def image(config)
    "#{config.docker.image.user}/#{config.docker.image.name}"
  end

  def container(config)
    "#{config.docker.container.name}-#{config.docker.image.name}"
  end
end
