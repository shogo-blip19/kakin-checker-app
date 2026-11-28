class UsersController < ApplicationController
    def new
        @user =User.new(
            preset_titles_attributes: [
                { game_title: "タイトル①" },
                { game_title: "タイトル②" },
                { game_title: "タイトル③" }
            ]
        )
        @user.build_budget
        @initial_step = 0
    end

    def create
        @user = User.new(user_params)
        if @user.save
            auto_login(@user)
            redirect_to home_path, notice: t(".success")
        else
            @user.build_budget if @user.budget.nil?
            @initial_step = 0
            render :new, status: :unprocessable_content
        end
    end


    private
    def user_params
        params.require(:user).permit(:email, :password, :password_confirmation, preset_titles_attributes: [ :game_title ], budget_attributes: [ :amount ])
    end

    def not_authenticated
        redirect_to login_path, alert: t("sessions.require_login")
    end
end
