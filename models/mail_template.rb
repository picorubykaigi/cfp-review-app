class MailTemplate < Spreadsheet
  sheet 'Mails', headers: true
  attributes :name, :subject, :body
end
