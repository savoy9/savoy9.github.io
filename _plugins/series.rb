# Series posts keep the episode in `title`. Places that show a title on its own
# (browser tab, social card, feed) use `full_title`, which adds the series.
module SeriesTitle
  FEED_TITLE = "post.title"

  def self.full_title(data)
    return data["title"] unless data["series"]

    series = data["series"]
    series += ", Part #{data['series_part']}" if data["series_part"]
    "#{data['title']} | #{series}"
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  site.posts.docs.each { |post| post.data["full_title"] = SeriesTitle.full_title(post.data) }
end

# jekyll-feed has no title setting, so point its built-in template at full_title.
Jekyll::Hooks.register :pages, :pre_render do |page|
  next unless page.url == "/feed.xml"
  raise "jekyll-feed template no longer uses #{SeriesTitle::FEED_TITLE}" unless page.content.include?(SeriesTitle::FEED_TITLE)

  page.content = page.content.gsub(SeriesTitle::FEED_TITLE, "post.full_title")
end
