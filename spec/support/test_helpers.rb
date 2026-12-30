RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include ActiveJob::TestHelper

  config.before(:each) do
    clear_enqueued_jobs
  end

  if defined?(Bullet) && Bullet.enable?
    config.before(:each, type: :request) do
      Bullet.start_request
    end

    config.after(:each, type: :request) do
      Bullet.perform_out_of_channel_notifications if Bullet.notification?
      Bullet.end_request
    end
  end
end
