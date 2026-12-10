class AddGithubTokenToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :github_token, :string
    add_column :users, :github_synced_at, :datetime
  end
end
