class SyncGithubCommitJob < ApplicationJob
  queue_as :default

  def perform(user)
    Sync::Github.new(user).sync_commits
  end
end
