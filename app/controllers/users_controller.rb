class UsersController < ApplicationController
	skip_before_action :authenticate_user!, only: :login
  def login
    user = User.find_by(email: params[:email])

    if user&.valid_password?(params[:password])
      token = JWT.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }, Rails.application.secret_key_base)
      render json: { user: { id: user.id, name: user.name, email: user.email, role: user.role }, token: token }
    else
      render json: { error: 'Invalid credentials' }, status: :unauthorized
    end
  end
end
