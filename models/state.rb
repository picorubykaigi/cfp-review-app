class State < Spreadsheet
  SUBMITTED = 'submitted'
  SOFT_ACCEPTED = 'soft accepted'
  SOFT_WAITLISTED = 'soft waitlisted'
  SOFT_REJECTED = 'soft rejected'
  ACCEPTED = 'accepted'
  WAITLISTED = 'waitlisted'
  REJECTED = 'rejected'
  NOT_ACCEPTED = 'not accepted'

  FINAL_OF = {
    SOFT_ACCEPTED => ACCEPTED,
    SOFT_WAITLISTED => WAITLISTED,
    SOFT_REJECTED => REJECTED
  }.freeze

  SOFT = [SOFT_ACCEPTED, SOFT_WAITLISTED, SOFT_REJECTED].freeze
  FINAL = [ACCEPTED, WAITLISTED, REJECTED].freeze
  ALL = [SUBMITTED, SOFT_ACCEPTED, SOFT_WAITLISTED, SOFT_REJECTED,
         ACCEPTED, WAITLISTED, REJECTED].freeze

  ORDER = {
    ACCEPTED => 0, SOFT_ACCEPTED => 1,
    WAITLISTED => 2, SOFT_WAITLISTED => 3,
    REJECTED => 4, SOFT_REJECTED => 5,
    SUBMITTED => 6
  }.freeze

  LABEL_CLASS = {
    ACCEPTED => 'label-success', SOFT_ACCEPTED => 'label-success',
    WAITLISTED => 'label-warning', SOFT_WAITLISTED => 'label-warning',
    REJECTED => 'label-danger', SOFT_REJECTED => 'label-danger'
  }.freeze

  include Timestamped
  include Authored

  sheet 'States', headers: true
  attributes :id, :created_at, :updated_at, :email, :proposal_row, :state

  class << self
    def label_of(value) = (value == REJECTED ? NOT_ACCEPTED : value)
  end

  def value = (state.to_s.empty? ? SUBMITTED : state)

  def label = State.label_of(value)

  def label_class
    found = LABEL_CLASS[value]
    found.nil? ? 'label-default' : found
  end

  def submitted? = value == SUBMITTED
  def soft? = SOFT.include?(value)
  def finalized? = FINAL.include?(value)
  def final = FINAL_OF[value]
  def accepted? = value == ACCEPTED

  def order
    found = ORDER[value]
    found.nil? ? ORDER.size : found
  end
end
