class ApplicationController < ActionController::API
  # protect_from_forgery with: :null_session
	before_action :authenticate_user!

  def authenticate_user!
    token = request.headers['Authorization']&.split(' ')&.last
    decoded = decode_token(token)

    if decoded && decoded["user_id"]
      @current_user = User.find_by(id: decoded["user_id"])
    else
      render json: { error: 'Not Authorized' }, status: :unauthorized
    end
  end

  def current_user
    @current_user
  end

  private

  def decode_token(token)
    begin
      JWT.decode(token, Rails.application.secret_key_base).first
    rescue JWT::DecodeError
      nil
    end
  end
end
