# 書き込むときに created_at と updated_at を入れる。
module Timestamped
  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def create(attrs)
      now = JS.global.cfpNow.to_s
      super({ created_at: now, updated_at: now }.merge(attrs))
    end
  end
end
