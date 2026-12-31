class Proposal < Spreadsheet
  TALK = 'Talk Session(20min固定)'
  SHOWCASE = 'Showcase Session'

  # Google フォームの回答シートは1行目が質問文なので質問の順に書く。
  sheet nil, headers: false
  attributes :timestamp, :email, :title, :format, :abstract, :details,
             :pitch, :demo, :name, :bio, :github, :x_account

  has_one :tag, class_name: 'Tag', foreign_key: :proposal_row, primary_key: :row

  def tags = (tag.nil? ? [] : tag.list)

  def tags_text = Tag.to_text(tags)

  def update_tags(list)
    text = Tag.to_text(list)
    tag.nil? ? Tag.create(proposal_row: row, tags: text) : tag.update(tags: text)
  end

  def format_label = (talk? ? 'Talk' : 'Showcase')

  def talk? = format == TALK

  def submitted_by?(reviewer) = reviewer.identified_by?(email)
end
