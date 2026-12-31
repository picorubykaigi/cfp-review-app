class MailTemplates
  def initialize
    @list = []
  end

  # 同じ名前の行が複数あるときは最初の行が勝つ。
  def fetch
    list = []
    MailTemplate.all.each do |template|
      next if template.name.empty? || list.any? { |existing| existing.name == template.name }

      list << template
    end
    @list = list
  end

  def names = @list.map { |template| template.name }
  def empty? = @list.empty?

  def subject_of(name)
    found = of(name)
    found.nil? ? '' : found.subject
  end

  def body_of(name)
    found = of(name)
    found.nil? ? '' : found.body
  end

  private

  def of(name) = @list.find { |template| template.name == name }
end
