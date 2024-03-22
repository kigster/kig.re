# frozen_string_literal: true
#
# require 'jekyll/tagging'

require_relative 'lib/tags'
require_relative 'lib/quiz'
require_relative 'lib/filters'

::Liquid::Template.register_tag('index_off', Jekyll::Tags::IndexOff)
::Liquid::Template.register_tag('index_on', Jekyll::Tags::IndexOn)
::Liquid::Template.register_tag('link_to', Jekyll::Tags::LinkToTag)
::Liquid::Template.register_tag('render_time', Jekyll::Tags::RenderTimeTag)
::Liquid::Template.register_tag('lightbox_image', Jekyll::Tags::LightboxImageTag)
::Liquid::Template.register_tag('macro', Jekyll::Tags::MacroTag)


