class Sync::Base
  attr_reader :user

  def initialize(user)
    @user = user
  end

  protected

  def log(message)
    Rails.logger.info("[#{self.class.name}] #{user.email} — #{message}")
  end
end
