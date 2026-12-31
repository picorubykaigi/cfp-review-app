class Userinfo < Funicular::Resource
  origin  { 'https://www.googleapis.com' }
  headers { { 'Authorization' => "Bearer #{Session.current.token}" } }

  attributes :email

  endpoint :me, get: '/oauth2/v3/userinfo'
end
