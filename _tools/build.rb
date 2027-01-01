#!/usr/bin/env ruby
# Builds the five language pages (de, fr, es, it, pl) and sitemap.xml from
# _tools/pages.yml and _tools/benchmark.yml. Run from the repository root:
#   ruby _tools/build.rb
# Jekyll skips folders that start with an underscore, so nothing here is published.
require "yaml"
require "erb"

Encoding.default_external = Encoding::UTF_8

ROOT = File.expand_path("..", __dir__)
BASE = "https://volodymyr-vasylyshyn.github.io/awesome-visual-artist-resources/"
REPORT = "https://doi.org/10.5281/zenodo.25214676"
DATASET = "https://huggingface.co/datasets/artvolo/websites-for-visual-artists-2026"
# Study #2 (January 2027): the paper by its DOI, the Zenodo record, the tables.
STUDY2 = "https://doi.org/10.5281/zenodo.25880269"
STUDY2_RECORD = "https://zenodo.org/records/25880269"
STUDY2_DATASET = "https://huggingface.co/datasets/artvolo/visual-artist-online-sales-benchmarks-2026"
STUDY2_NAME = "How Visual Artists Actually Sell Art Online, 2026"
PAGES = YAML.load_file(File.join(__dir__, "pages.yml"))
BENCHMARK = YAML.load_file(File.join(__dir__, "benchmark.yml"))
LANGS = PAGES.keys

# key, name, official site, slug in ArtFond's comparison article (nil for ArtFond itself)
PLATFORMS = [
  ["artfond", "ArtFond", nil, nil],
  ["squarespace", "Squarespace", "https://www.squarespace.com", "squarespace"],
  ["format", "Format", "https://www.format.com", "format"],
  ["pixpa", "Pixpa", "https://www.pixpa.com", "pixpa"],
  ["cargo", "Cargo", "https://cargo.site", "cargo"],
  ["wix", "Wix", "https://www.wix.com", "wix"],
  ["artwork_archive", "Artwork Archive", "https://www.artworkarchive.com", "artwork-archive"],
  ["artlogic", "Artlogic", "https://artlogic.net", "artlogic"]
].freeze

# Cells per platform: artwork record, certificate, site languages, hreflang.
# A symbol is a key in pages.yml; a string is printed as it is.
CELLS = {
  "artfond" => [:has, :coa_artfond, :lang_artfond, "6/6*"],
  "squarespace" => [:nd, :nd, :lang_weglot, "0/6"],
  "format" => [:captions, :nd, :lang_weglot, "0/6"],
  "pixpa" => [:captions, :nd, :lang_pixpa, "0/6"],
  "cargo" => [:nd, :nd, :nd, "0/6"],
  "wix" => [:nd, :nd, :lang_wix, "0/6"],
  "artwork_archive" => [:inventory, :coa_aa, :lang_aa, :not_measured],
  "artlogic" => [:inventory, :coa_artlogic, :lang_artlogic, :not_measured]
}.freeze

def url(lang)
  lang == "en" ? BASE : "#{BASE}#{lang}/"
end

# Non-breaking spaces the way each language sets them; applied to copy only.
def nbsp(text, lang)
  text = text.gsub(/(\d) (%|£|€|\$)/, '\1&nbsp;\2')
  return text unless lang == "fr"

  text.gsub(/ ([:;?»])/, '&nbsp;\1').gsub("« ", "«&nbsp;")
end

def alternates
  (["en"] + LANGS).map { |l| %(<link rel="alternate" hreflang="#{l}" href="#{url(l)}">) }
                  .push(%(<link rel="alternate" hreflang="x-default" href="#{BASE}">)).join("\n")
end

TEMPLATE = ERB.new(<<~HTML, trim_mode: "-")
  <!DOCTYPE html>
  <html lang="<%= lang %>">
  <head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><%= t["title"] %></title>
  <meta name="description" content="<%= t["description"] %>">
  <link rel="canonical" href="<%= url(lang) %>">
  <%= alternates %>
  <meta property="og:title" content="<%= t["title"] %>">
  <meta property="og:description" content="<%= t["description"] %>">
  <meta property="og:url" content="<%= url(lang) %>">
  <meta property="og:type" content="article">
  <style>
  body{font:16px/1.55 -apple-system,BlinkMacSystemFont,"Segoe UI",Helvetica,Arial,sans-serif;color:#1f2328;background:#fff;margin:0}
  main{max-width:1012px;margin:0 auto;padding:32px 16px 48px}
  h1{font-size:2em;line-height:1.25;border-bottom:1px solid #d1d9e0;padding-bottom:.3em}
  h2{font-size:1.5em;margin-top:1.6em;border-bottom:1px solid #d1d9e0;padding-bottom:.3em}
  a{color:#0969da}
  nav{font-size:14px;margin-bottom:24px}
  nav a,nav strong{margin-right:12px}
  .scroll{overflow-x:auto}
  table{border-collapse:collapse;width:100%;font-size:14px}
  caption{text-align:left;color:#59636e;padding-bottom:8px}
  th,td{border:1px solid #d1d9e0;padding:6px 10px;text-align:left;vertical-align:top}
  thead th{background:#f6f8fa}
  .note,footer{color:#59636e;font-size:14px}
  @media (prefers-color-scheme:dark){body{background:#0d1117;color:#f0f6fc}a{color:#4493f8}h1,h2,th,td{border-color:#3d444d}thead th{background:#151b23}.note,footer,caption{color:#9198a1}}
  </style>
  </head>
  <body>
  <main>
  <nav aria-label="Languages">
  <a href="<%= BASE %>" hreflang="en" lang="en">English</a>
  <%- LANGS.each do |l| -%>
  <%- if l == lang -%>
  <strong aria-current="page"><%= PAGES[l]["name"] %></strong>
  <%- else -%>
  <a href="<%= url(l) %>" hreflang="<%= l %>" lang="<%= l %>"><%= PAGES[l]["name"] %></a>
  <%- end -%>
  <%- end -%>
  </nav>
  <h1><%= t["h1"] %></h1>
  <p><%= t["lead"] % { report: %(<a href="#{REPORT}" hreflang="en"><cite lang="en">Websites for Visual Artists, 2026</cite></a>) } %></p>
  <p class="note"><%= t["disclosure"] %></p>
  <p><a href="<%= BASE %>" hreflang="en"><%= t["list_link"] %></a></p>

  <h2><%= t["table_title"] %></h2>
  <div class="scroll">
  <table>
  <thead>
  <tr><% t["cols"].each do |col| %><th scope="col"><%= col %></th><% end %></tr>
  </thead>
  <tbody>
  <%- PLATFORMS.each do |key, name, site, slug| -%>
  <tr>
  <th scope="row"><a href="<%= site || t["landing"] %>"><%= name %></a></th>
  <td><%= t["built"][key] %></td>
  <%- CELLS[key].each do |cell| -%>
  <td><%= cell.is_a?(Symbol) ? t[cell.to_s] : cell %></td>
  <%- end -%>
  <%- if slug -%>
  <td><a href="https://artfond.me/<%= lang %>/blog/artfond-<%= t["versus_slug"] %>-<%= slug %>"><%= t["versus"] % name %></a></td>
  <%- else -%>
  <td><a href="<%= t["landing"] %>"><%= t["src_landing"] %></a></td>
  <%- end -%>
  </tr>
  <%- end -%>
  </tbody>
  </table>
  </div>
  <%- t["notes"].each do |note| -%>
  <p class="note"><%= note %></p>
  <%- end -%>

  <h2><%= t["data_title"] %></h2>
  <ul>
  <%- bench["items"].each do |head, text| -%>
  <li><strong><%= head %></strong> <%= text %></li>
  <%- end -%>
  </ul>
  <p class="note"><%= bench["note"] %></p>

  <h2><%= t["sources_title"] %></h2>
  <ul>
  <li><a href="<%= REPORT %>" hreflang="en"><%= t["src_report"] %></a></li>
  <li><a href="<%= DATASET %>" hreflang="en"><%= t["src_data"] %></a></li>
  <li><a href="<%= STUDY2 %>" hreflang="en"><%= t["src_report"].sub("Websites for Visual Artists, 2026", STUDY2_NAME) %></a>, <a href="<%= STUDY2_RECORD %>" hreflang="en"><%= STUDY2_RECORD.delete_prefix("https://") %></a>, <a href="<%= STUDY2_DATASET %>" hreflang="en">Hugging Face</a></li>
  <li><a href="<%= t["study2"] %>"><%= t["src_study2"] %></a></li>
  <li><a href="<%= t["compare"] %>"><%= t["src_compare"] %></a></li>
  <li><a href="<%= t["landing"] %>"><%= t["src_landing"] %></a></li>
  <li><a href="https://artfond.me/<%= lang %>/open-calls"><%= t["src_calls"] %></a></li>
  <li><a href="<%= t["guide"] %>"><%= t["src_guide"] %></a></li>
  </ul>
  <footer><p><%= t["footer"] %> <a href="https://github.com/volodymyr-vasylyshyn/awesome-visual-artist-resources">GitHub</a></p></footer>
  </main>
  </body>
  </html>
HTML

def deep_nbsp(value, lang)
  case value
  when String then nbsp(value, lang)
  when Array then value.map { |v| deep_nbsp(v, lang) }
  when Hash then value.transform_values { |v| deep_nbsp(v, lang) }
  else value
  end
end

LANGS.each do |lang|
  t = deep_nbsp(PAGES[lang], lang).merge(PAGES[lang].slice("landing", "compare", "guide", "versus_slug"))
  bench = deep_nbsp(BENCHMARK[lang], lang)
  Dir.mkdir(File.join(ROOT, lang)) unless Dir.exist?(File.join(ROOT, lang))
  File.write(File.join(ROOT, lang, "index.html"), TEMPLATE.result(binding))
end

links = (["en"] + LANGS).map { |l| %(    <xhtml:link rel="alternate" hreflang="#{l}" href="#{url(l)}"/>) }
                        .push(%(    <xhtml:link rel="alternate" hreflang="x-default" href="#{BASE}"/>)).join("\n")
entries = (["en"] + LANGS).map { |l| "  <url>\n    <loc>#{url(l)}</loc>\n#{links}\n  </url>" }.join("\n")
File.write(File.join(ROOT, "sitemap.xml"), <<~XML)
  <?xml version="1.0" encoding="UTF-8"?>
  <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
  #{entries}
  </urlset>
XML

# Self-check: every page names every other one, and every table has 8 rows.
LANGS.each do |lang|
  html = File.read(File.join(ROOT, lang, "index.html"))
  (["en"] + LANGS).each { |l| raise "#{lang}: no hreflang #{l}" unless html.include?(%(hreflang="#{l}" href="#{url(l)}")) }
  raise "#{lang}: #{html.scan('<th scope="row">').size} rows" unless html.scan('<th scope="row">').size == PLATFORMS.size
  raise "#{lang}: unfilled cell" if html.include?("<td></td>")
end
puts "built #{LANGS.join(', ')} and sitemap.xml"
