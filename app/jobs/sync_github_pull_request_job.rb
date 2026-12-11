class SyncGithubPullRequestJob < ApplicationJob
  queue_as :default

  def perform(user)
    Sync::Github.new(user).sync_pull_requests
  end
end
