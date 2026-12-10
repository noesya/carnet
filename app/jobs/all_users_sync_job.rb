class AllUsersSyncJob < ApplicationJob

  def perform
    User.all.each do |user|
      SyncCalendarJob.perform_later(user)
    end
  end

end
