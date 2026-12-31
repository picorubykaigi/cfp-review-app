class Tag < Spreadsheet
  include Timestamped
  include Authored

  sheet 'Tags', headers: true
  attributes :id, :created_at, :updated_at, :email, :proposal_row, :tags
end
