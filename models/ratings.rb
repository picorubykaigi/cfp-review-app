class Ratings
  UNRATED = -1.0

  def initialize
    @by_row = {}
  end

  # 同じ人の行が複数あるときは最後の行が勝つ。
  def fetch
    ratings = Rating.all
    @by_row = {}
    ratings.each { |rating| set_latest(rating) }
  end

  def of(row)
    found = @by_row[row]
    found.nil? ? [] : found
  end

  def save(row, score, comment)
    rating = by_current_user_for(row)
    if rating.nil?
      set_latest(Rating.create(proposal_row: row, score: score, comment: comment))
    else
      rating.update(score: score, comment: comment)
    end
  end

  def by_current_user_for(row)
    of(row).find { |rating| rating.reviewer == Reviewers.current }
  end

  def rated?(row) = !by_current_user_for(row).nil?

  # 自分が採点するまで他人の点数は見えない。自分の proposal は採点できないので未採点でも見える
  def scores_visible?(proposal) = rated?(proposal.row) || submitted_by_current_user?(proposal)

  def comments_visible?(proposal) = !submitted_by_current_user?(proposal)

  def ratable?(proposal) = !submitted_by_current_user?(proposal)

  def count(row) = scores(row).size

  def average(row)
    list = scores(row)
    return UNRATED if list.empty?

    total(list).fdiv(list.size)
  end

  def standard_deviation(row)
    list = scores(row)
    return UNRATED if list.size < 2

    mean = total(list).fdiv(list.size)
    squared = list.map { |score| (score - mean) * (score - mean) }
    Math.sqrt(total(squared).fdiv(list.size))
  end

  def average_text(row) = to_text(average(row))
  def standard_deviation_text(row) = to_text(standard_deviation(row))

  def scores(row) = of(row).map { |rating| rating.score.to_f }.reject { |score| score <= 0 }

  def to_text(value) = (value == UNRATED ? '' : value.round(1).to_s)

  def total(list) = list.inject(0) { |sum, value| sum + value }

  private

  # 同じ人の評価は、古いものを新しいもので置き換える。
  def set_latest(rating)
    row = rating.proposal_row.to_i
    return if row == 0

    list = of(row)
    index = list.index { |existing| existing.reviewer == rating.reviewer }
    if index.nil?
      list << rating
    else
      list[index] = rating
    end
    @by_row[row] = list
  end

  def submitted_by_current_user?(proposal) = proposal.submitted_by?(Reviewers.current)
end
