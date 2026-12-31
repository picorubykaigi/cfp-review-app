class Proposal < Spreadsheet
  TALK = 'Talk Session(20min固定)'
  SHOWCASE = 'Showcase Session'

  # Google フォームの回答シートは1行目が質問文なので質問の順に書く。
  sheet nil, headers: false
  attributes :timestamp, :email, :title, :format, :abstract, :details,
             :pitch, :demo, :name, :bio, :github, :x_account

  def format_label = (talk? ? 'Talk' : 'Showcase')

  def talk? = format == TALK

  def submitted_by?(reviewer) = reviewer.identified_by?(email)
end
