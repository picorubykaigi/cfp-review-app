class Proposals
  TEST_ROWS = [2, 3, 4, 7].freeze

  def initialize(list = [])
    @list = list
  end

  def fetch
    @list = Proposal.all!.reject { |proposal| TEST_ROWS.include?(proposal.row) }
  end

  def size = @list.size
  def empty? = @list.empty?
  def [](index) = @list[index]
  def each = @list.each { |proposal| yield proposal }
  def each_with_index = @list.each_with_index { |proposal, index| yield proposal, index }

  def find(row) = @list.find { |proposal| proposal.row == row }

  def index_of(row)
    found = -1
    @list.each_with_index { |proposal, index| found = index if proposal.row == row }
    found
  end

  def matching(speaker, title, format)
    Proposals.new(@list.select do |proposal|
      matches?(proposal.name, speaker) &&
        matches?(proposal.title, title) &&
        matches?(proposal.format_label, format)
    end)
  end

  def tagged(query)
    return self if query.empty?

    Proposals.new(@list.select { |proposal| matches?(proposal.tags_text, query) })
  end

  def in_state(value)
    return self if value.empty?

    Proposals.new(@list.select { |proposal| proposal.state.value == value })
  end

  def sorted(key, desc)
    Proposals.new(@list.sort do |left, right|
      order = compare(left, right, key, desc)
      order == 0 ? (left.row <=> right.row) : order
    end)
  end

  def compare(left, right, key, desc)
    case key
    when 'ratings'
      compare_count(left, right, desc)
    when 'standard_deviation'
      compare_visible(left, right, desc) do
        left.standard_deviation <=> right.standard_deviation
      end
    when 'title'
      flip(left.title <=> right.title, desc)
    when 'speaker'
      flip(left.name <=> right.name, desc)
    when 'format'
      flip(left.format_label <=> right.format_label, desc)
    when 'tags'
      flip(left.tags_text <=> right.tags_text, desc)
    when 'state'
      flip(left.state.order <=> right.state.order, desc)
    else # score, reset
      compare_visible(left, right, desc) do
        left.average_rating <=> right.average_rating
      end
    end
  end

  def compare_count(left, right, desc)
    order = flip(left.rating_count <=> right.rating_count, desc)
    # 人数が同数のときは timestamp 順
    order == 0 ? newest_first(left, right) : order
  end

  def compare_visible(left, right, desc)
    left_hidden = !left.scores_visible?
    right_hidden = !right.scores_visible?
    if left_hidden && right_hidden
      newest_first(left, right)
    elsif left_hidden != right_hidden
      flip(left_hidden ? -1 : 1, desc)
    else
      flip(yield, desc)
    end
  end

  def newest_first(left, right) = (right.timestamp <=> left.timestamp)

  def flip(order, desc) = (desc ? -order : order)

  def matches?(text, query)
    return true if query.empty?

    text.downcase.include?(query.downcase)
  end
end
