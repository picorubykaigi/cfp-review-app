# 書き込むときに email にいまのレビュアーを入れる。
module Authored
  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def create(attrs)
      super({ email: Session.current.email }.merge(attrs))
    end
  end

  def update(attrs)
    super({ email: Session.current.email }.merge(attrs))
  end

  def reviewer = Reviewers.find_or_build(email)
end
