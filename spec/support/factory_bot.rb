# create(:project) instead of FactoryBot.create(:project) in specs.
RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
end
