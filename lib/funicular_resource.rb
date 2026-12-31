# まだ存在しない Funicular::Resource の代役。使う側のコードの形を確かめるためのもの。
# 提案: https://github.com/picoruby/funicular/issues/36
module Funicular
  class Resource
    include Funicular::Model::Validations

    class Error < StandardError
      attr_reader :status

      def initialize(status, message)
        super(message)
        @status = status
      end
    end

    class Invalid < StandardError; end

    class << self
      def origin(&block)
        @origin = block if block
        @origin || superclass.origin
      end

      def headers(&block)
        @headers = block if block
        @headers || superclass.headers
      end

      def attributes(*names)
        @attribute_names = names
        names.each { |name| define_method(name) { @attributes[name] } }
      end

      def attribute_names = @attribute_names

      # path の {名前} には渡した属性と location の値が入る。
      def endpoint(name, options)
        @endpoints ||= {}
        @endpoints[name] = [options.keys.first, options.values.first]
      end

      def all = remember(perform(:all))

      def create(attrs)
        new(attrs).validate!
        record = perform(:create, attrs)
        records << record
        record
      end

      # all で読んだレコードと create で足したレコード。関連はここから探す。
      def records = (@records ||= [])

      def remember(list) = (@records = list)

      # 覚えているレコード（records）から探す。通信はしない。
      def has_many(name, class_name:, foreign_key:, primary_key: :id)
        define_method(name) do
          key = send(primary_key).to_s
          Object.const_get(class_name).records.select { |record| record.send(foreign_key).to_s == key }
        end
      end

      def has_one(name, class_name:, foreign_key:, primary_key: :id)
        define_method(name) do
          key = send(primary_key).to_s
          Object.const_get(class_name).records.find { |record| record.send(foreign_key).to_s == key }
        end
      end

      # ブロックがなければ結果を返し、失敗は例外にする。
      # ブロックがあれば Funicular::Model と同じく (結果, エラー) を渡す。
      def perform(name, attrs = {})
        begin
          result = call_endpoint(name, attrs)
        rescue Error => error
          raise unless block_given?
        end
        block_given? ? yield(result, error) : result
      end

      # レスポンス -> 属性の Hash（1件）か、その配列（複数件）
      def decode(_name, body)
        attrs = {}
        attribute_names.each { |name| attrs[name] = body[name.to_s] }
        attrs
      end

      # 属性の Hash -> リクエストの本文
      def encode(_name, attrs) = attrs

      # @return [Array] [status, body]。body は Hash か nil。
      def request(method, url, body)
        options = { 'method' => method.to_s.upcase, 'headers' => headers.call }
        unless body.nil?
          options['headers'] = options['headers'].merge('Content-Type' => 'application/json')
          options['body'] = JSON.generate(body)
        end
        # fetch のブロックは呼び出しの後続行より先に走る。
        out = [0, nil]
        JS.global.fetch(url, options) do |response|
          status = response[:status].to_s.to_i
          begin
            out = [status, JSON.parse(response.to_binary.to_s)]
          rescue
            out = [status, nil]
          end
        end
        out
      end

      private

      def call_endpoint(name, attrs)
        method, path = @endpoints[name]
        attrs.each { |key, value| path = path.sub("{#{key}}", value.to_s) while path.include?("{#{key}}") }
        status, body = request(method, "#{origin.call}#{path}", method == :get ? nil : encode(name, attrs))
        raise Error.new(status, error_message(body)) unless status >= 200 && status < 300

        decoded = decode(name, body)
        decoded.is_a?(Array) ? decoded.map { |item| new(item) } : new(attrs.merge(decoded))
      end

      def error_message(body)
        error = body.is_a?(Hash) ? body['error'] : nil
        error.is_a?(Hash) ? error['message'].to_s : error.to_s
      end
    end

    def initialize(attributes)
      @attributes = attributes
    end

    # レコードの送り先。属性ではないものを path に入れるときに上書きする。
    def location = {}

    # 変えた属性のみ送る。送信に成功するまで自分の値は変えない。
    def update(attrs)
      merged = @attributes.merge(attrs)
      self.class.new(merged).validate!
      self.class.perform(:update, attrs.merge(location))
      @attributes = merged
      self
    end

    def validate!
      raise Invalid, errors.full_messages.join(', ') unless valid?
    end
  end
end
