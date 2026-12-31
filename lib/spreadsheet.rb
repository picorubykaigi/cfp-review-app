# スプレッドシートの1タブを1テーブル、1行を1レコードとして扱う。
# 行番号（row）は「いまどこにあるか」を表すもので、属性には入れない。
class Spreadsheet < Funicular::Resource
  class MissingColumn < Funicular::Resource::Error; end

  origin  { "https://sheets.googleapis.com/v4/spreadsheets/#{Spreadsheet.spreadsheet_id}" }
  headers { { 'Authorization' => "Bearer #{Spreadsheet.token}" } }

  class << self
    # どのスプレッドシートをどのトークンで読むかをブロックで渡す。
    # ブロックは通信のたびに呼ばれる。シートを選び直したりトークンを取り直したり
    # すると次の通信から新しい値になる。
    #
    #   Spreadsheet.spreadsheet_id { config.sheet_id }
    #   Spreadsheet.token { session.token }
    def spreadsheet_id(&block)
      return @spreadsheet_id = block if block

      @spreadsheet_id.call
    end

    def token(&block)
      return @token = block if block

      @token.call
    end

    # tab が nil なら先頭のタブを読む。
    #
    # 1行目は見出しとして読み飛ばす。
    # headers: true  なら1行目の列名で属性を探す。列を並べ替えてもよい。
    # headers: false なら attributes に書いた順に A 列から当てはめる。
    def sheet(tab, headers:)
      @tab = tab
      @header_row = headers
      prefix = tab.nil? ? '' : "#{tab}!"

      endpoint :header,      get:  "/values/#{prefix}1:1"
      endpoint :all,         get:  "/values/#{prefix}A1:Z"
      endpoint :create,      post: "/values/#{prefix}A1:Z:append?valueInputOption=USER_ENTERED&insertDataOption=INSERT_ROWS"
    end

    # タブが無いと Google Sheets API は 400 を返す。
    # all は空の配列を返し、all! は例外を投げる。
    def all
      all!
    rescue Funicular::Resource::Error => error
      raise unless error.status == 400

      []
    end

    def all! = perform(:all)

    def create(attrs)
      attrs = { id: generate_id }.merge(attrs) if attribute_names.include?(:id)
      super(attrs)
    end

    # ブラウザで振るので同時に足しても重ならないように乱数の UUID にする。
    def generate_id = JS.global[:crypto].randomUUID.to_s

    # まだ読んでいなければ1行目のみ読む。
    def columns
      if @columns.nil?
        @header_row ? perform(:header) : read_header([])
      end
      @columns
    end

    def decode(name, body)
      case name
      when :header
        read_header((body['values'] || [[]]).first || [])
        {}
      when :all
        rows = body['values'] || []
        read_header(rows.first || [])
        list = []
        rows.each_with_index { |cells, index| list << to_attributes(cells).merge(row: index + 1) if index > 0 }
        list
      when :create
        { row: row_of(body['updates']['updatedRange']) }
      else
        {}
      end
    end

    # 渡されなかった列は nil にする。Google Sheets API は nil のセルを書き換えない。
    def encode(_name, attrs)
      { values: [columns.map { |name| attrs.key?(name) ? attrs[name].to_s : nil }] }
    end

    private

    def read_header(first_row)
      names = column_names(first_row)
      check_missing(names)
      check_id_column(names)
      @columns = names
    end

    def column_names(first_row)
      @header_row ? first_row.map { |cell| cell.to_s.strip.to_sym } : attribute_names
    end

    # 足りない列は使うときではなく読んだときに知らせる。
    def check_missing(names)
      missing = attribute_names - names
      return if missing.empty?

      raise MissingColumn.new(0, "「#{@tab}」タブの1行目に #{missing.join(', ')} がありません")
    end

    # id は A 列に置く決まりにする。行を探すときに A 列のみ読めば済む。
    def check_id_column(names)
      return if !attribute_names.include?(:id) || names.first == :id

      raise MissingColumn.new(0, "「#{@tab}」タブの A 列を id にしてください")
    end

    # Google Sheets API は行末の空セルを省くので足りない列は空文字にする。
    def to_attributes(cells)
      attrs = {}
      columns.each_with_index { |name, index| attrs[name] = cells[index].to_s }
      attrs
    end

    # e.g. 'Ratings!A8:E8' -> 8
    def row_of(range) = range.split('!').last[1..-1].to_i
  end

  attr_reader :row

  def initialize(attributes)
    @row = attributes[:row]
    super(attributes.reject { |name, _value| name == :row })
  end
end
