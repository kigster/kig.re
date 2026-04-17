# Overview

This project is meant to generate the static HTML blog of Konstantin Gredeskoul, hosted on https://kig.re/

The blog being static has many advanatages, such as being able to be served via CDN, etc. Currently it's served by nginx.

## Technical Details

In this repo we are using Ruby (see `.ruby-version` for version), and nodejs.

What's important is that most of the interesting files are located in:

* `jekyll/v2` directory contains the current contents of the site and is a typical Jekyll-generated layout, however it was generated with a very old version of Jekyll, which we tried to keep updated as we built this out.

* `jekyll/bin` directory contains some helpful scripts

* `jekyll/lib` directory contains custom extensions to Jekyll written in Ruby and used by the build process.

You can completely ignore:

* `jekyll/graphics` (it contains various logos)
  
* `jekyll/resume`
  
* `jekyll/templates`

However, Makefile may have some helpful high-level commands that can be useful, so do explore that.

## Working with the kig.re content

The idea behind this repo was to use Jekyll with AsciiDoc as a rendering engine, that would allow using `*.adoc` format for pages and posts instead of an inferior markdown. However, this required some customization, and over the years the jekyll/v2 folder — became a project in of itself, — and also became harder and harder to upgrade and manage and regenerate pages correctly. Now the technical difficulties are in the way of my ability to write and post.

## Folder `jekyll/v2`

This folder is the Jekyll Application generated many years ago and customized heavily. Please review the package.json and all the `gulp` commands, as well as `sass` and how it's used. 

Jekyll configuration is in the file `_config.yml`. 

Gems used are in the `Gemfile`.

NodeJS packages used are in the `package.json`.  This includes `gulp` task manager.

We have quite a bit of SASS files in `_sass` folder, which gets compiled into `assets/css` folder.

In generate, the rake command `bundle exec rake jekyll:build` inside `jekyll/v2` folder, runs `gulp` tasks to compile all SASS into CSS, and then continues on with the Jekyll's rake task to build the rest of the pages. 

# Claude & My Own Goals with this Repo

Switch to a modern site generator, perhaps closest to the jekyll conceptiually, so it's familiar, but review say top 3 blog site generators or platforms to choose a new way of publishing at https://kig.re/

## Astro

Main Site: https://astro.build
Documentation: https://docs.astro.build/en/getting-started/
Setting up Astro: https://docs.astro.build/en/tutorial/1-setup/1/
  and further pages.

To install:

npm create astro@latest

### Architecture:

- Astro is a static site generator but for this project we can assume there is also a tiny server backend that has access to PostgreSQL database. Therefore it might be a good idea to add registration and login/logout to this site, and make email required field, and have them confirm their account by clicking on the unique link. This all requires a tiny backend. Whatever people use most commonly with Astra is probably fine, but if there is no strong leading technology, let's lean on Rails 8 API only.

### LLM Involvement

I think that once an article is written and ready to be published, it needs to be run through either a script or in some other fashion, because we can pass the ASCII doc to LLM with a system prompt such as:

> Your job is #1 find any inaccuracies and highlight them by crossing the font and making incorrect statements bold red (asciidoc style). You your job #2 is fact-checking the rest of the post. Where inaccurracies are found, please make a "danger" admonitotion within the AsciiDoc file wrappout inaccuracy up, and then followed by an "INFO" admonition explaining the actual truth. Use your web search skills for that, especially against wikipedia.org

### Requirements:

* This will be a migration from Jekyll but a complete redesign of the UI. 
* Stong support for SEO, keywords (possibly auto-generated)
* Post categories and tags (post can be long to one category, but have as many tags as makes sense)
* Table of contents accessible from anywhere, and when it's "hidden" the control that shows it should be very visible still.
* Cross-syndication to Medium and Substack, and a short version to LinkedIn. 
* The new design should be:
  - much more modern, have on hover animation and perhaps vantajs type interactive background (perhaps behind the main text, but "white space")
  - san serif font and bold modern section headering.
  - a panel (perhaps omni-present) with the links to my top projects I'd like to show case with a single sentence description, with a resume icon below it within the panel that links to the PDF version of my latest resume
  - allow space for graphics and pictures and instagram feed.
* THe site should have several additional pages available via a dropdown from the navigation, with the following titles.
  - Current projects either Open Source or Commercial Unreleased
  - Complete List of Open Source Projects simila to https://reinvent.one/#open-source
  - Short Bio of the Author
  - Conferences and Slides

### Seconondary Requirements:

- Retain an existing Google Analytics ID and the script but, and figure out how to create singular "deploy" or "version change" in in Google Analytics indicating version swap. That way if the traffic changes after the deplouy we'll know about it

- Currently, I am paying quite a bit for mailchimp which gets mayb 1 subscriber per 6 months. It would be good to replace it with something else.

## Next Steps

Please create a PLAN.md at the root of the folder outlining what are the steps to take the repo from it's current stage (note: besides content we'll be likely throwing most away. 
