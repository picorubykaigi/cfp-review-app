class Rating < Spreadsheet
  include Timestamped
  include Authored

  sheet 'Ratings', headers: true
  attributes :created_at, :updated_at, :email, :proposal_row, :score, :comment
end
