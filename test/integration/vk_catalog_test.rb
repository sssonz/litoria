require "test_helper"

class VkCatalogTest < ActionDispatch::IntegrationTest
  setup do
    @saved_token = ENV["LITORIA_PREVIEW_TOKEN"]
    ENV["LITORIA_PREVIEW_TOKEN"] = SecureRandom.hex(32)
    @headers = { "REMOTE_ADDR" => "127.0.0.1", "X-Litoria-Preview" => ENV.fetch("LITORIA_PREVIEW_TOKEN") }
    host! "localhost"
  end

  teardown { ENV["LITORIA_PREVIEW_TOKEN"] = @saved_token }

  test "reader sees the published work created through the site and subsequent chapter changes" do
    password = SecureRandom.hex(16)
    author = User.create!(username: "vk_test_admin", email: "vk-test@example.org", role: "admin", password: password)
    fandom = Fandom.create!(name: "Тестовый фэндом VK")
    post login_path, params: { email: author.email, password: password }
    assert_redirected_to admin_root_path
    post works_path, params: { work: { title: "Тестовый роман", summary: "Описание", rating: "18+", work_type: "original", status: "ongoing", fandom_id: fandom.id } }
    work = author.works.find_by!(title: "Тестовый роман")
    assert_redirected_to work_path(work)
    get "/api/v1/works", params: { q: "тестовый роман" }, headers: @headers
    assert_response :success
    assert_equal [ work.id ], response.parsed_body.fetch("works").pluck("id")
    chapter = work.chapters.create!(title: "Финал", body: "Текст главы", position: 1)
    path = "/api/v1/works/#{work.id}/chapters/#{chapter.id}"
    get path, headers: @headers
    assert_nil response.parsed_body.dig("chapter", "poll")
    poll = chapter.build_chapter_poll(question: "Что дальше?", ends_at: 1.day.from_now)
    %w[Остаться Уехать].each_with_index { |label, i| poll.options.build(label: label, position: i + 1) }
    poll.save!
    get path, headers: @headers
    assert_equal "open", response.parsed_body.dig("chapter", "poll", "status")
    poll.update!(closed_at: Time.current, author_comment: "Продолжу историю в следующей главе.")
    get path, headers: @headers
    assert_equal poll.author_comment, response.parsed_body.dig("chapter", "poll", "author_comment")
    work.update!(status: "draft")
    get path, headers: @headers
    assert_response :not_found
  end

  test "catalog requires both the local address and the preview credential" do
    get "/api/v1/works", headers: @headers.except("X-Litoria-Preview")
    assert_response :not_found
    get "/api/v1/works", headers: @headers.merge("REMOTE_ADDR" => "192.0.2.1")
    assert_response :not_found
  end
end
