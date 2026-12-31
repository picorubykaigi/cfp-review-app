class Proposal < Spreadsheet
  TALK = 'Talk Session(20min固定)'
  SHOWCASE = 'Showcase Session'
  UNRATED = -1.0

  # Google フォームの回答シートは1行目が質問文なので質問の順に書く。
  sheet nil, headers: false
  attributes :timestamp, :email, :title, :format, :abstract, :details,
             :pitch, :demo, :name, :bio, :github, :x_account

  has_many :ratings, class_name: 'Rating', foreign_key: :proposal_row, primary_key: :row
  has_one :tag, class_name: 'Tag', foreign_key: :proposal_row, primary_key: :row
  has_one :saved_state, class_name: 'State', foreign_key: :proposal_row, primary_key: :row

  def rating_by_current_user = ratings.find { |rating| rating.reviewer == Reviewers.current }

  def rate(score, comment)
    rating = rating_by_current_user
    if rating.nil?
      Rating.create(proposal_row: row, score: score, comment: comment)
    else
      rating.update(score: score, comment: comment)
    end
  end

  def rated? = !rating_by_current_user.nil?

  # 自分が採点するまで他人の点数は見えない。自分の proposal は採点できないので未採点でも見える
  def scores_visible? = rated? || submitted_by_current_user?

  def comments_visible? = !submitted_by_current_user?

  def ratable? = !submitted_by_current_user?

  def rating_count = scores.size

  def average_rating
    list = scores
    return UNRATED if list.empty?

    total(list).fdiv(list.size)
  end

  def standard_deviation
    list = scores
    return UNRATED if list.size < 2

    mean = total(list).fdiv(list.size)
    squared = list.map { |score| (score - mean) * (score - mean) }
    Math.sqrt(total(squared).fdiv(list.size))
  end

  def average_rating_text = rating_text(average_rating)
  def standard_deviation_text = rating_text(standard_deviation)

  # まだ行のないプロポーザルは submitted として扱う。
  def state = (saved_state || State.new(state: State::SUBMITTED))

  def update_state(value)
    saved_state.nil? ? State.create(proposal_row: row, state: value) : saved_state.update(state: value)
  end

  def tags = (tag.nil? ? [] : tag.list)

  def tags_text = Tag.to_text(tags)

  def update_tags(list)
    text = Tag.to_text(list)
    tag.nil? ? Tag.create(proposal_row: row, tags: text) : tag.update(tags: text)
  end

  def format_label = (talk? ? 'Talk' : 'Showcase')

  def talk? = format == TALK

  def submitted_by?(reviewer) = reviewer.identified_by?(email)

  private

  def submitted_by_current_user? = submitted_by?(Reviewers.current)

  def scores = ratings.map { |rating| rating.score.to_f }.reject { |score| score <= 0 }

  def rating_text(value) = (value == UNRATED ? '' : value.round(1).to_s)

  def total(list) = list.inject(0) { |sum, value| sum + value }
end
