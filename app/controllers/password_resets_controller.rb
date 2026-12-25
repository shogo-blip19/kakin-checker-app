class PasswordResetsController < ApplicationController
  rate_limit to: 5, within: 1.minute, only: :create,
             with: -> { redirect_to new_password_reset_path, alert: t("password_resets.rate_limited") }
  before_action :set_user_from_token, only: %i[ edit update ]

  def new; end

  def create
    user = User.find_by(email: params[:email].to_s)
    user&.deliver_reset_password_instructions!

    redirect_to login_path, notice: t(".sent")
  end

  def edit; end

  def update
    permitted = params.expect(user: %i[ password password_confirmation ])
    @user.password_confirmation = permitted[:password_confirmation]

    if @user.change_password(permitted[:password])
      redirect_to login_path, notice: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_user_from_token
    @token = params[:token]
    @user = User.load_from_reset_password_token(@token)

    redirect_to new_password_reset_path, alert: t("password_resets.invalid_token") if @user.blank?
  end
end
