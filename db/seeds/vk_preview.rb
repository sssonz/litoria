# Run explicitly with bin/rails runner db/seeds/vk_preview.rb.
require "json"
require "stringio"

abort "Импорт предназначен для локального проекта" unless Rails.env.development?
source = JSON.parse(File.read(Rails.root.join("db/seeds/vk_catalog.json"), encoding: "UTF-8"))
site_editions = [ "Между строк", "Пока горят фонари", "Долги ночного города" ]
approved_chapters = JSON.parse(File.read(Rails.root.join("db/seeds/vk_poll_mapping.json"), encoding: "UTF-8"))

def import_poll!(chapter, data)
  if (existing = chapter.chapter_poll)
    raise "На главе уже есть другой вопрос: #{chapter.title}" unless existing.question == data.fetch("question")
    return
  end
  poll = chapter.build_chapter_poll(question: data.fetch("question"))
  poll.ends_at = 14.days.from_now.end_of_day unless data["closed_at"]
  data.fetch("options").each { |option| poll.options.build(option.slice("position", "label")) }
  poll.save!
  data.fetch("votes").each do |vote|
    reader = User.find_by!(username: vote.fetch("reader"))
    poll.cast_vote!(reader: reader, option: poll.options.find_by!(position: vote.fetch("position")))
  end
  poll.update!(closed_at: data["closed_at"]) if data["closed_at"]
end

ApplicationRecord.transaction do
  source.each do |item|
    title = item.fetch("title")
    if site_editions.include?(title)
      if (target = approved_chapters[title])
        work = Work.joins(:user).find_by!(title: title, users: { username: "admin" })
        chapter = work.chapters.find_by!(title: target)
        question = item.fetch("chapters").filter_map { |row| row["poll"] }.sole
        import_poll!(chapter, question)
      end
      next
    end

    author = User.find_by!(username: item.fetch("author"))
    work = author.works.find_or_initialize_by(title: title)
    if work.new_record?
      fandom = Fandom.find_or_create_by!(name: item.fetch("fandom")) do |record|
        record.description = item["fandom_description"]
      end
      work.update!(item.slice("summary", "work_type", "status", "rating").merge(fandom: fandom))
    end
    item.fetch("tags").each do |attributes|
      tag = Tag.find_or_create_by!(attributes.slice("name", "kind"))
      work.tags << tag unless work.tags.exists?(tag.id)
    end
    item.fetch("chapters").each do |attributes|
      chapter = work.chapters.find_or_initialize_by(title: attributes.fetch("title"))
      if chapter.new_record?
        position = attributes.fetch("position")
        raise "Нужна сверка нумерации у #{title}" if work.chapters.exists?(position: position)
        chapter.update!(attributes.slice("body", "position"))
      end
      import_poll!(chapter, attributes["poll"]) if attributes["poll"]
    end
    next if work.cover.attached?
    filename = item.fetch("cover")
    content = File.binread(Rails.root.join("db/seeds/vk_covers", filename))
    work.cover.attach(io: StringIO.new(content), filename: filename)
  end
end
puts "Каталог содержит #{Work.count} произведений, #{Chapter.count} глав, #{ChapterPoll.count} голосований."
