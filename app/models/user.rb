# == Schema Information
#
# Table name: users
#
#  id                            :uuid             not null, primary key
#  calendar_synced_at            :datetime
#  email                         :string           default(""), not null
#  encrypted_password            :string           default(""), not null
#  first_name                    :string
#  github_commit_synced_at       :datetime
#  github_pull_request_synced_at :datetime
#  github_token                  :string
#  last_name                     :string
#  remember_created_at           :datetime
#  reset_password_sent_at        :datetime
#  reset_password_token          :string
#  created_at                    :datetime         not null
#  updated_at                    :datetime         not null
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#
class User < ApplicationRecord
  devise  :database_authenticatable,
          # :registerable, # Pour créer un compte en local, sans SSO
          :rememberable,
          :omniauthable,
          omniauth_providers: [:saml]

  scope :ordered, -> { order(:last_name, :first_name)}

  has_many :actions, dependent: :destroy
  has_many :notes, dependent: :destroy

  def self.from_omniauth(auth)
    user = User.where(email: auth.uid.downcase).first_or_initialize do |u|
      u.password = "#{Devise.friendly_token[0,20]}!"
    end
    user.first_name = auth.info.first_name if auth.info.first_name.present?
    user.last_name = auth.info.last_name if auth.info.last_name.present?
    user.save
    user
  end

  def to_s
    first_name.present? ? "#{first_name} #{last_name}" : "#{email}"
  end
end
