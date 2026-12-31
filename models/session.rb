class Session
  attr_reader :email, :token

  def self.current = @current ||= new

  def initialize
    @token = ''
    @email = ''
  end

  def identify
    @email = Userinfo.perform(:me).email.to_s
  rescue Funicular::Resource::Error
    @email = ''
  end

  def token=(value)
    @token = value.to_s
  end

  def signed_in? = !@token.empty?
  def identified? = !@email.empty?
end
