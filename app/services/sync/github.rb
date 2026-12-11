class Sync::Github < Sync::Base

  SINCE = "2026-01-01"

  def sync_commits
    return unless should_sync?
    started_at = Time.current
    total = 0
    client.list_repos.each_with_index do |repo, index|
      log("#{index + 1}. #{repo.full_name}")
      begin
        page = client.commits(repo.full_name, author: login, since: commits_since)
        total += page.size
        page.each do |data|
          Sync::Github::Commit.new(data, repo, user).save_action!
        end
      rescue Octokit::Conflict
        log("#{repo.full_name}: repo vide")
      end
    end
    log("#{total} commits")
    stamp(:github_commit_synced_at, started_at)
  end

  def sync_pull_requests
    return unless should_sync?
    started_at = Time.current
    items = client.search_issues("author:#{login} type:pr sort:updated-desc updated:>=#{pull_requests_since}").items
    items.each do |data|
      Sync::Github::PullRequest.new(data, user).save_action!
    end
    log("#{items.size} pull requests")
    stamp(:github_pull_request_synced_at, started_at)
  end

  private

  # On enregistre started_at (et non l'heure de fin) : tout ce qui est arrivé
  # pendant le sync est rejoué à la prochaine exécution, sans doublon grâce à
  # l'idempotence par source_id. Si le rate limit a épuisé le budget —
  # auto_paginate s'arrête alors silencieusement — le sync est partiel et le
  # marqueur n'avance pas.
  def stamp(column, at)
    if client.rate_limit.remaining.zero?
      log("rate limit GitHub épuisé : sync partiel, #{column} non avancé")
    else
      user.update_columns(column => at)
    end
  end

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
