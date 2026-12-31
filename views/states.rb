module StatesView
  def render_state_filter
    select(class: 'f-state', onchange: :on_filter_state) do
      option(value: '') { 'All' }
      State::ALL.each { |value| option(value: value) { State.label_of(value) } }
      ''
    end
  end

  def render_state_label(proposal)
    span(class: "label #{proposal.state.label_class} label-compact") { proposal.state.label }
  end

  def render_state_header(proposal)
    div(class: 'state-header') do
      div(class: 'info-item-heading') { 'Status' }
      render_state_label(proposal)
      div(class: 'state-buttons') { render_full_state_buttons(proposal) }
      ''
    end
  end

  def render_state_buttons(proposal)
    row = proposal.row
    if proposal.state.submitted?
      render_state_button('Accept', row, State::SOFT_ACCEPTED, 'btn-success')
      render_state_button('Waitlist', row, State::SOFT_WAITLISTED, 'btn-warning')
      render_state_button('Reject', row, State::SOFT_REJECTED, 'btn-danger')
    elsif proposal.state.soft?
      render_state_button('Reset Status', row, State::SUBMITTED, 'btn-default')
    end
    ''
  end

  def render_full_state_buttons(proposal)
    row = proposal.row
    render_state_buttons(proposal)
    if proposal.state.soft?
      render_state_button('Finalize State', row, proposal.state.final, 'btn-warning')
    elsif proposal.state.finalized?
      render_state_button('Hard Reset', row, State::SUBMITTED, 'btn-danger')
    end
    ''
  end

  def render_state_button(label, row, new_state, style)
    button(class: "btn btn-xs #{style}", onclick: ->(*_event) { set_state(row, new_state) }) { label }
  end
end
