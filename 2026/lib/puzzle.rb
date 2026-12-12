# Turns an adventofcode.com puzzle page (stdin) into markdown (stdout).

require 'cgi/escape'

def strip_tags(html) = html.gsub(/<[^>]+>/, '')

def markdown(html)
  html.
    gsub(%r{<pre><code>(.*?)</code></pre>}m) { "```\n#{strip_tags($1).chomp}\n```\n\n" }.
    gsub(%r{<h2[^>]*>(.*?)</h2>}m) { "## #{$1.gsub(/\A-+ | -+\z/, '')}\n\n" }.
    gsub(%r{<li>(.*?)</li>}m) { "- #{$1.strip}\n" }.
    gsub(%r{</?ul>}, "\n").
    gsub(%r{<code><em>(.*?)</em></code>}m, '**`\1`**').
    gsub(%r{<em[^>]*>(.*?)</em>}m, '**\1**').
    gsub(%r{<code>(.*?)</code>}m, '`\1`').
    gsub(%r{<a href="([^"]+)"[^>]*>(.*?)</a>}m, '[\2](\1)').
    gsub(%r{</p>}, "\n\n").
    then { strip_tags _1 }.
    then { CGI.unescapeHTML _1 }.
    gsub(/\n{3,}/, "\n\n").
    strip
end

page = STDIN.read
parts = page.scan(%r{<article class="day-desc">(.*?)</article>}m).flatten
abort 'No puzzle text found in the page' if parts.empty?

answers = page.scan(%r{<p>Your puzzle answer was <code>(.*?)</code>}).flatten

parts.each_with_index do |part, index|
  puts markdown(part)
  puts "\n**Accepted answer for part #{index + 1}: `#{answers[index]}`**" if answers[index]
  puts
end
