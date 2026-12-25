require "rails_helper"

RSpec.describe "PasswordResets", type: :request do
  let(:user) { create(:user, email: "me@example.com") }

  describe "GET /password_resets/new" do
    it "正常に表示されること" do
      get new_password_reset_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('name="email"')
    end
  end

  describe "POST /password_resets" do
    it "登録済みのメールアドレスなら、メールが1通送られ、ログイン画面に戻ること" do
      user

      expect { post password_resets_path, params: { email: "me@example.com" } }
        .to change { ActionMailer::Base.deliveries.size }.by(1)
      expect(response).to redirect_to(login_path)
    end

    it "メールの宛先と、再設定用のトークンが正しいこと" do
      post password_resets_path, params: { email: user.email }

      mail = ActionMailer::Base.deliveries.last
      expect(mail.to).to eq [ user.email ]
      expect(mail.text_part.body.decoded).to include(user.reload.reset_password_token)
    end

    it "未登録のメールアドレスでも、メールは送られず、同じ画面・同じ文言になること" do
      user
      post password_resets_path, params: { email: "me@example.com" }
      registered_message = flash[:notice]

      expect { post password_resets_path, params: { email: "unknown@example.com" } }
        .not_to change { ActionMailer::Base.deliveries.size }
      expect(response).to redirect_to(login_path)
      expect(flash[:notice]).to eq registered_message
    end
  end

  describe "GET /password_resets/:token/edit" do
    it "有効なトークンなら、再設定画面が表示されること" do
      user.generate_reset_password_token!

      get edit_password_reset_path(user.reload.reset_password_token)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("user[password_confirmation]")
    end

    it "不正なトークンなら、入力画面にリダイレクトされること" do
      get edit_password_reset_path("invalid")

      expect(response).to redirect_to(new_password_reset_path)
    end

    it "有効期限を過ぎたトークンなら、入力画面にリダイレクトされること" do
      user.generate_reset_password_token!
      token = user.reload.reset_password_token

      travel_to(2.hours.from_now) do
        get edit_password_reset_path(token)

        expect(response).to redirect_to(new_password_reset_path)
      end
    end
  end

  describe "PATCH /password_resets/:token" do
    let(:token) { user.reload.reset_password_token }
    let(:valid_params) { { user: { password: "newpassword456", password_confirmation: "newpassword456" } } }

    before { user.generate_reset_password_token! }

    it "パスワードを変更し、ログイン画面に戻って、新しいパスワードでログインできること" do
      patch password_reset_path(token), params: valid_params

      expect(response).to redirect_to(login_path)
      post login_path, params: { email: "me@example.com", password: "newpassword456" }
      expect(response).to redirect_to(home_path)
    end

    it "変更後は、トークンが使えなくなること(使い捨て)" do
      used_token = token
      patch password_reset_path(used_token), params: valid_params

      get edit_password_reset_path(used_token)

      expect(response).to redirect_to(new_password_reset_path)
    end

    it "確認用パスワードが一致しない場合は、変更されず、エラーが表示されること" do
      expect {
        patch password_reset_path(token),
              params: { user: { password: "newpassword456", password_confirmation: "different789" } }
      }.not_to change { user.reload.crypted_password }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "有効期限を過ぎたトークンでは、変更できないこと" do
      expired_token = token

      travel_to(2.hours.from_now) do
        expect { patch password_reset_path(expired_token), params: valid_params }
          .not_to change { user.reload.crypted_password }
        expect(response).to redirect_to(new_password_reset_path)
      end
    end
  end
end
