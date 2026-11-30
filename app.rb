require "./lib/loader"
require_relative "./lib/logging/request_logger"

class App < Sinatra::Base
  if ENV.key?("SENTRY_DSN")
    use Sentry::Rack::CaptureExceptions
  end

  use Logging::RequestLogger, exclude_params: []

  configure do
    set :log_level, Logger::DEBUG
    SemanticLogger.default_level = :debug
    SemanticLogger.add_appender(io: $stdout, level: :trace)
  end

  configure :production do
    set :log_level, Logger::INFO
    SemanticLogger.default_level = :info
  end

  configure :production, :staging do
    set :dump_errors, false
  end

  get "/authorize/user/:user_name" do
    authorize_user(params["user_name"])
  end

  get "/authorize/user/:user_name/*" do
    authorize_user(params["user_name"])
  end

private

  def authorize_user(user_name)
    user = User.find(username: user_name)

    return 404 unless user

    json "control:Cleartext-Password": user.password
  end
end
