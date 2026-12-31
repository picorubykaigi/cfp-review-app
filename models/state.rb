class State < Spreadsheet
  include Timestamped
  include Authored

  sheet 'States', headers: true
  attributes :id, :created_at, :updated_at, :email, :proposal_row, :state
end
