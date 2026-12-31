class Tags
  SEPARATOR = ','
  BLANKS = [' ', "\t", "\n", "\r"].freeze

  def initialize
    @by_row = {}
    @tags = {}
  end

  # 同じプロポーザルの行が複数あるときは最後の行が勝つ。
  def fetch
    tags = Tag.all
    @by_row = {}
    @tags = {}
    tags.each do |tag|
      row = tag.proposal_row.to_i
      next if row == 0

      @tags[row] = tag
      @by_row[row] = parse(tag.tags)
    end
  end

  def of(row)
    found = @by_row[row]
    found.nil? ? [] : found
  end

  def text(row) = to_text(of(row))

  def save(row, list)
    if @tags.key?(row)
      @tags[row].update(tags: to_text(list))
    else
      @tags[row] = Tag.create(proposal_row: row, tags: to_text(list))
    end
    @by_row[row] = list
  end

  def all
    names = []
    @by_row.each { |_row, list| list.each { |tag| names << tag unless names.include?(tag) } }
    names.sort
  end

  # e.g. 'b, a, , a' -> ['a', 'b']
  def parse(text)
    list = []
    start = 0
    index = 0
    size = text.size
    while index <= size
      if index == size || text[index, 1] == SEPARATOR
        name = trimmed(text, start, index)
        list << name unless name.nil? || list.include?(name)
        start = index + 1
      end
      index += 1
    end
    list.sort
  end

  # text の from...to を前後の空白を落として返す。空なら nil。
  def trimmed(text, from, to)
    from += 1 while from < to && blank?(text[from, 1])
    to -= 1 while to > from && blank?(text[to - 1, 1])
    from < to ? text[from, to - from] : nil
  end

  def blank?(char) = BLANKS.include?(char)

  def to_text(list) = list.join(', ')
end
