class SplitGithubSyncedAtToUsers < ActiveRecord::Migration[8.1]
  def change
    rename_column :users, :github_synced_at, :github_commit_synced_at
    add_column :users, :github_pull_request_synced_at, :datetime
  end
end
