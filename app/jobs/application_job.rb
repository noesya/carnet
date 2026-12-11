class ApplicationJob < ActiveJob::Base
  # Erreurs transitoires (réseau, instabilité de GitHub) : on retente en
  # espaçant de plus en plus. Les erreurs durables (401, 404, ...) crashent.
  retry_on  Faraday::ConnectionFailed,
            Octokit::BadGateway,
            Octokit::InternalServerError,
            Octokit::ServiceUnavailable,
            wait: :exponentially_longer,
            attempts: 3
end
