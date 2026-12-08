require "test_helper"

class InvitedMembersTest < ActionDispatch::IntegrationTest
  setup do
    @password = SecureRandom.hex(16)
    @admin = User.create!(username: "invite-admin", email: "invite-admin@example.test", password: @password, role: "admin")
    @author = User.create!(username: "invite-writer", email: "invite-writer@example.test", password: @password, role: "user")
    @fandom = Fandom.create!(name: "Тест приглашений")
    @work = @author.works.create!(work_attributes)
    @chapter = @work.chapters.create!(title: "У двери", body: "Текст главы", position: 1)
  end

  def work_attributes
    { title: "Новая история", summary: "Описание", status: "ongoing", work_type: "original", rating: "16+", fandom_id: @fandom.id }
  end

  def token_for(email)
    Invitation.issue!(email: email, admin: @admin)
  end

  def accept(email, name)
    post invitation_path, params: { invitation_token: token_for(email), username: name, password: @password }
    assert_redirected_to root_path
  end

  test "only an administrator issues a single-use link and new readers can return" do
    get root_path
    assert_response :success
    assert_select "a[href=?]", admin_root_path, count: 0
    get work_path(@work)
    assert_no_match @work.summary, response.body
    post admin_invitations_path, params: { email: "reader@example.test" }
    assert_response :forbidden
    post login_path, params: { email: @admin.email, password: @password }
    assert_redirected_to admin_root_path
    get admin_root_path
    assert_select "a[href=?]", admin_invitations_path
    post admin_invitations_path, params: { email: "reader@example.test" }
    assert_response :created
    url = css_select("input#invite_url").first["value"]
    token = Rack::Utils.parse_query(URI(url).query).fetch("invitation_token")
    delete logout_path
    get invitation_path, params: { invitation_token: token }
    assert_response :success
    assert_difference "User.count" do
      post invitation_path, params: { invitation_token: token, username: "invited-reader", password: @password, role: "admin" }
    end
    assert_redirected_to root_path
    get root_path
    assert_match @work.title, response.body
    assert_select "a[href=?]", new_work_path
    get fandom_path(@fandom)
    assert_match @work.title, response.body
    post invitation_path, params: { invitation_token: token, username: "again", password: @password }
    assert_response :gone
    get admin_root_path
    assert_redirected_to login_path
    delete logout_path
    post member_login_path, params: { email: "reader@example.test", password: @password }
    assert_redirected_to root_path
  end

  test "existing account needs original password and expired links are closed" do
    post member_login_path, params: { email: @author.email, password: @password }
    assert_response :unprocessable_entity
    token = token_for(@author.email)
    post invitation_path, params: { invitation_token: token, password: "wrong" }
    assert_response :unprocessable_entity
    assert_not @author.invited?
    assert_no_difference "User.count" do
      post invitation_path, params: { invitation_token: token, password: @password }
    end
    assert @author.invited?
    expired = token_for("late@example.test")
    travel 8.days do
      post invitation_path, params: { invitation_token: expired, username: "late", password: @password }
      assert_response :gone
    end
  end

  test "members manage their own works and comments only" do
    accept("reader@example.test", "reader")
    post works_path, params: { work: work_attributes.merge(title: "Моя история") }
    own = Work.find_by!(title: "Моя история")
    assert_redirected_to work_path(own)
    patch work_path(own), params: { work: { title: "После правки" } }
    assert_equal "После правки", own.reload.title
    patch work_path(@work), params: { work: { title: "Чужая" } }
    assert_response :not_found
    delete work_path(@work)
    assert_response :forbidden
    post work_comments_path(@work), params: { comment: { body: "Первый" } }
    comment = @work.comments.find_by!(body: "Первый")
    patch comment_path(comment), params: { comment: { body: "Исправлено" } }
    assert_equal "Исправлено", comment.reload.body
    foreign = @chapter.comments.create!(body: "От автора", user: @author)
    patch comment_path(foreign), params: { comment: { body: "Чужое" } }
    assert_response :not_found
    delete comment_path(foreign)
    assert_response :forbidden
    delete comment_path(comment)
    assert_not Comment.exists?(comment.id)
    delete work_path(own)
    assert_redirected_to works_path
    @work.update!(status: "draft")
    get work_chapter_path(@work, @chapter)
    assert_response :not_found
    post work_comments_path(@work), params: { comment: { body: "скрыто" } }
    assert_response :not_found
    get fandom_path(@fandom)
    assert_no_match @work.title, response.body
  end

  test "author chooses a chapter, reader votes once and administrator closes it" do
    accept(@author.email, @author.username)
    get work_chapter_path(@work, @chapter)
    assert_select "a[href=?]", new_work_chapter_poll_path(@work, @chapter)
    data = { chapter_poll: { question: "Куда идти?", deadline: Date.tomorrow.iso8601, option_labels: %w[Лес Город] } }
    post work_chapter_poll_path(@work, @chapter), params: data
    assert_response :redirect
    poll = @chapter.reload.chapter_poll
    assert_predicate poll.ends_at, :future?
    delete logout_path
    vote_path = vote_work_chapter_poll_path(@work, @chapter)
    assert_no_difference "ChapterPollVote.count" do
      post vote_path, params: { option_id: poll.options.first.id }
    end
    accept("vote@example.test", "vote-reader")
    get work_chapter_path(@work, @chapter)
    assert_select "form[action=?]", vote_path
    patch close_work_chapter_poll_path(@work, @chapter)
    assert_response :forbidden
    post work_chapter_poll_path(@work, @chapter), params: data
    assert_response :forbidden
    assert_difference "ChapterPollVote.count", 1 do
      2.times { post vote_path, params: { option_id: poll.options.first.id } }
    end
    get work_chapter_path(@work, @chapter)
    assert_match "Твой голос учтён", response.body
    delete logout_path
    post login_path, params: { email: @admin.email, password: @password }
    patch close_work_chapter_poll_path(@work, @chapter), params: { author_comment: "Продолжим в лесу" }
    assert_predicate poll.reload, :closed?
    assert_no_difference "ChapterPollVote.count" do
      post vote_path, params: { option_id: poll.options.last.id }
    end
    get work_chapter_path(@work, @chapter)
    assert_match "Продолжим в лесу", response.body
    assert_match "100%", response.body
    assert_select "form[action=?]", vote_path, count: 0
    delete work_path(@work)
    assert_not ChapterPoll.exists?(poll.id)
  end
end
