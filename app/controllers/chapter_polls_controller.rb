class ChapterPollsController < ApplicationController
  before_action :require_member_access
  before_action :find_chapter
  before_action :require_poll_manager, except: :vote

  def new
    return redirect_to_current_poll if @chapter.chapter_poll

    @poll = @chapter.build_chapter_poll
    @option_labels = []
  end

  def create
    return redirect_to_current_poll if @chapter.chapter_poll

    submitted = params.expect(chapter_poll: [ :question, :deadline, option_labels: [] ])
    @option_labels = Array(submitted[:option_labels]).first(4)
    @poll = @chapter.build_chapter_poll(question: submitted[:question])

    if Array(submitted[:option_labels]).size > 4
      @poll.errors.add(:base, "Можно добавить не больше четырёх вариантов.")
      return render :new, status: :unprocessable_content
    end

    @option_labels.map { |label| label.to_s.squish }.reject(&:blank?).each_with_index do |label, index|
      @poll.options.build(label: label, position: index + 1)
    end

    @deadline = submitted[:deadline]
    if @deadline.present?
      begin
        date = Date.iso8601(@deadline)
        @poll.ends_at = Time.find_zone!("Europe/Moscow").local(date.year, date.month, date.day).end_of_day
        raise ArgumentError unless @poll.ends_at.future?
      rescue ArgumentError
        @poll.errors.add(:base, "Выберите сегодняшнюю или будущую дату.")
        return render :new, status: :unprocessable_entity
      end
    end

    if @poll.save
      redirect_back_to_chapter(poll_notice: "Голосование открыто.")
    else
      render :new, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    redirect_to_current_poll
  end

  def close
    poll = @chapter.chapter_poll || raise(ActiveRecord::RecordNotFound)
    poll.with_lock do
      poll.update!(closed_at: poll.closed_at || Time.current, author_comment: params[:author_comment].to_s.strip.presence || poll.author_comment)
    end
    redirect_back_to_chapter(poll_notice: "Голосование завершено.")
  end

  def vote
    poll = @chapter.chapter_poll || raise(ActiveRecord::RecordNotFound)
    option = poll.options.find(params.expect(:option_id))
    poll.cast_vote!(reader: current_user, option: option)
    redirect_back_to_chapter(poll_notice: "Голос принят. Теперь видны результаты.")
  rescue ActiveRecord::RecordNotUnique
    redirect_back_to_chapter(poll_alert: "Твой голос уже учтён.")
  rescue ActiveRecord::RecordInvalid => error
    message = if error.record.errors.of_kind?(:base, :poll_closed)
      "Голосование уже завершено."
    else
      "Твой голос уже учтён."
    end
    redirect_back_to_chapter(poll_alert: message)
  end

  private

  def find_chapter
    @work = visible_work_scope.find(params[:work_id])
    @chapter = @work.chapters.find(params[:chapter_id])
  end

  def require_poll_manager
    head :forbidden unless @chapter.poll_manageable_by?(current_user)
  end

  def redirect_back_to_chapter(**messages)
    redirect_to work_chapter_path(@work, @chapter, anchor: "chapter-poll"),
                status: :see_other, flash: messages
  end

  def redirect_to_current_poll
    redirect_back_to_chapter(poll_alert: "У этой главы уже есть голосование.")
  end
end
