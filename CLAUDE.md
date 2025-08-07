# Overview

This project is meant to generate the static HTML blog of Konstantin Gredeskoul, hosted on https://kig.re/

The blog being static has many advanatages, such as being able to be served via CDN, etc. Currently it's served by nginx.

## Technical Details

In this repo we are using Ruby (search for `.ruby-version` to find which version of Ruby), and nodejs.

What's important is that most of the interesting files are located in:

* `jekyll/v2` directory contains the conents of the site and is a typical Jekyll-generated layout, however it was generated with a very old version of Jekyll, which we tried to keep updated as we built this out.

* `jekyll/bin` directory contains some helpful scripts

* `jekyll/lib` directory contains custom extensions to Jekyll written in Ruby and used by the build process.

You can completely ignore:

* `jekyll/graphics` (it contains various logos)
  
* `jekyll/resume`
  
* `jekyll/templates`

However, Makefile may have some helpful high-level commands that can be useful, so do explore that.

## Working with the kig.re content

The idea behind this repo was to use Jekyll with AsciiDoc as a rendering engine,  that would allow using *.adoc format for pages and posts instead of an inferior markdown. However, this required some customization, and over the years the jekyll/v2 folder — became a project in of itself, — and also became harder and harder to upgrade and manage and regenerate pages correctly.

## Folder `jekyll/v2`

This folder is the Jekyll Application generated many years ago and customized heavily. Please review the package.json and all the `gulp` commands, as well as `sass` and how it's used. 

Jekyll configuration is in the file `_config.yml`. 

Gems used are in the `Gemfile`.

NodeJS packages used are in the `package.json`.  This includes `gulp` task manager.

We have quite a bit of SASS files in `_sass` folder, which gets compiled into `assets/css` folder.

In generate, the rake command `bundle exec rake jekyll:build` inside `jekyll/v2` folder, runs `gulp` tasks to compile all SASS into CSS, and then continues on with the Jekyll's rake task to build the rest of the pages. 

## The goal

The goal is to ensure that the site is:

* modern, well designed and appealing
* easy to navigate and discover other posts
* it should be SEO-friendly
* there shouldn't be any JS errors
* there shouldn't be any spelling errors
* 

