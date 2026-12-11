class Sync::Github < Sync::Base

  SINCE = "2026-01-01"

  def sync_commits
    return unless should_sync?
    client.list_repos.each_with_index do |repo, index|
      log("#{index + 1}. #{repo.full_name}")
      begin
        client.commits(repo.full_name,
          author: login,
          since: commits_since
        ).each do |data|
          commit = Sync::Github::Commit.new(data, repo, user)
          commit.save_action!
        end
      rescue Octokit::Conflict
        log("#{repo.full_name}: repo vide")
      end
    end
    user.update_columns(github_commit_synced_at: Time.current)
  end

  def sync_pull_requests
    return unless should_sync?
    client.search_issues("author:#{login} type:pr sort:updated-desc updated:>=#{pull_requests_since}").items.each do |data|
      pull_request = Sync::Github::PullRequest.new(data, user)
      pull_request.save_action!
    end
    user.update_columns(github_pull_request_synced_at: Time.current)
  end

  private

  def commits_since
    [user.github_commit_synced_at, Time.zone.parse(SINCE)].compact.max.to_date.iso8601
  end

  def pull_requests_since
    [user.github_pull_request_synced_at, Time.zone.parse(SINCE)].compact.max.to_date.iso8601
  end

  def should_sync?
    user.github_token.present?
  end

  def client
    @client ||= Octokit::Client.new(access_token: user.github_token, auto_paginate: true)
  end

  def login
    @login ||= client.user.login
  end
end
