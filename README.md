# [kig.re](https://kig.re) Static Site

This repository contains the source code for Konstantin Gredeskoul's personal blog and website at [kig.re](https://kig.re).

## Architecture

The site is built using **Jekyll** with **AsciiDoc** as the primary content format, along with custom styling and a modern build pipeline.

### Directory Structure

```
├── jekyll/
│   ├── v2/               # Main Jekyll application (current version)
│   │   ├── _config.yml   # Jekyll configuration
│   │   ├── _posts/       # Blog posts in AsciiDoc format
│   │   ├── _sass/        # SASS stylesheets
│   │   ├── assets/       # Generated CSS, JS, and images
│   │   ├── gulpfile.js   # Build tasks for CSS/JS
│   │   ├── package.json  # Node.js dependencies
│   │   ├── Gemfile       # Ruby dependencies
│   │   └── Rakefile      # Ruby build tasks
│   ├── lib/              # Custom Ruby extensions and helpers
│   └── bin/              # Build and deployment scripts
├── Makefile              # High-level build commands
├── doc                   # Additional documentation
└── README.md             # This file
```

## Requirements

- **Ruby**: Version specified in `jekyll/v2/.ruby-version`
- **Node.js**: Version specified in `jekyll/v2/.nvmrc`
- **Bundler**: For Ruby dependency management
- **Yarn**: For Node.js dependency management

## Setup

### 1. Install Dependencies

**On macOS:**
```bash
# Install basic tools
brew bundle

# Install Ruby version
cd jekyll/v2
# use custom ruby installer
bash -c "$(curl -fsSL https://bit.ly/ruby-install-0-2-1)" -- 3.4.1`
rbenv install $(cat .ruby-version)

# Install Node.js version  
nvm install $(cat .nvmrc)
nvm use $(cat .nvmrc)

# Install Ruby gems
bundle install

# Install Node.js packages
yarn install
```

**On Linux:**
```bash
# Install Node.js and build tools
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
sudo apt-get install -y build-essential

# Follow similar steps as macOS for Ruby/Node setup
```

### 2. Using the Makefile (Recommended)

The project includes a comprehensive Makefile for common tasks:

```bash
# Install Ruby and dependencies, open in VSCode
make bundle

# Start development server
make start

# Deploy to production (requires proper setup)
make deploy
```

## Development

### Local Development Server

**Option 1: Using Rake (Recommended)**
```bash
cd jekyll/v2
bundle exec rake jekyll:preview
```
This will:
- Install Node.js dependencies
- Compile SASS to CSS using Gulp
- Start Jekyll with live reloading
- Open browser at http://localhost:4000

**Option 2: Using Rake commands individually**
```bash
cd jekyll/v2

# Clean build artifacts
bundle exec rake jekyll:clean

# Install dependencies
bundle exec rake jekyll:deps

# Build static site
bundle exec rake jekyll:generate

# Watch for changes
bundle exec rake jekyll:watch
```

### Build Pipeline

The site uses a two-stage build process:

1. **Gulp** (Node.js): Processes SASS → CSS and concatenates/minifies JS
2. **Jekyll** (Ruby): Processes AsciiDoc → HTML and builds static site

**Gulp Tasks:**
```bash
cd jekyll/v2

# Build all assets (CSS + JS)
yarn gulp

# Build only CSS
yarn gulp css

# Watch for SASS changes
yarn gulp watch

# Clean generated files
yarn gulp clean
```

**Jekyll Tasks:**
```bash
cd jekyll/v2

# Generate static site
bundle exec jekyll build

# Serve with live reload
bundle exec jekyll serve

# Clean _site directory
bundle exec jekyll clean
```

### Content Creation

**Create a new blog post:**
```bash
cd jekyll/v2
bundle exec rake jekyll:new["Your Post Title"]
```

This creates a new AsciiDoc file in `_posts/` with the proper filename and front matter.

**Content Format:**

- Blog posts use **AsciiDoc** format (`.adoc` files)
- Front matter in YAML format
- Images and assets go in `assets/images/`

### Styling

The site uses **SASS** with a modular architecture:

```
_sass/
├── style.scss           # Main stylesheet (imports all modules)
├── base/
│   ├── _variable.scss   # SASS variables
│   ├── _common.scss     # Common styles
│   ├── _media_query.scss # Responsive mixins
│   └── ...             # Other modules
```

**Key Features:**
- Modern SASS with `@use` syntax
- Responsive design with mobile-first approach
- Custom AsciiDoc styling
- Syntax highlighting for code blocks

## Deployment

**Production Build:**
```bash
cd jekyll/v2
bundle exec rake jekyll:production
```

This creates an optimized build in `_site/` with:
- Minified CSS and JavaScript
- Optimized images
- Prettified HTML

## Troubleshooting

**SASS compilation errors:**
- Ensure all `@use` imports have `as *` syntax
- Check that variables are properly imported in each SASS module

**Jekyll build errors:**
- Verify AsciiDoc files have proper front matter
- Check for syntax errors in `_config.yml`

**Node.js version issues:**
- Use `nvm use` in the `jekyll/v2` directory
- Ensure Node version matches `.nvmrc`

**Ruby version issues:**
- Use `rbenv local $(cat .ruby-version)` in `jekyll/v2`
- Run `bundle install` after switching Ruby versions

## Contributing

1. Create content in AsciiDoc format in `_posts/`
2. Follow existing naming conventions
3. Test locally before deploying
4. Run the full build pipeline to ensure everything works

## Copyright

&copy; Copyright 2010-2025 Konstantin Gredeskoul, all rights reserved.
