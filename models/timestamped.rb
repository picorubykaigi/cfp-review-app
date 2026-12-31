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

  def update(attrs)
    super({ updated_at: JS.global.cfpNow.to_s }.merge(attrs))
  end
end
