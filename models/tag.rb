class Tag < Spreadsheet
  SEPARATOR = ','
  BLANKS = [' ', "\t", "\n", "\r"].freeze

  include Timestamped
  include Authored

  sheet 'Tags', headers: true
  attributes :id, :created_at, :updated_at, :email, :proposal_row, :tags

  class << self
    # 読んだタグの名前すべて。
    def names
      found = []
      records.each { |record| record.list.each { |name| found << name unless found.include?(name) } }
      found.sort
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

  def list = Tag.parse(tags.to_s)
end
