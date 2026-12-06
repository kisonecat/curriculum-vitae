require 'rubygems'
require 'nokogiri'

`bibtex2html -d -r papers.bib`
doc = Nokogiri::HTML(File.open('papers.html'))

(doc/'.bibtexnumber').remove
(doc/'p').remove

items = (doc/'.bibtexitem').collect{ |x| x.inner_html.gsub( /\n/, ' ' ).gsub( /\[[^\]]*\]/, '' ) }
