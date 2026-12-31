class Rating < Spreadsheet
  include Timestamped
  include Authored

  sheet 'Ratings', headers: true
  attributes :id, :created_at, :updated_at, :email, :proposal_row, :score, :comment

  validates :score, numericality: {
    greater_than_or_equal_to: 1, less_than_or_equal_to: 5, message: 'must be between 1 and 5.'
  }
end
