require "rails_helper"

RSpec.describe "Pages", type: :request do
  it "未ログインでも利用規約を開けること" do
    get terms_path

    expect(response).to have_http_status(:success)
    expect(response.body).to include("利用規約", "禁止事項")
  end

  it "未ログインでもプライバシーポリシーを開けること" do
    get privacy_path

    expect(response).to have_http_status(:success)
    expect(response.body).to include("プライバシーポリシー", "利用目的")
  end

  it "新規登録画面に2つのページへのリンクがあること" do
    get new_user_path

    expect(response.body).to include(%(href="#{terms_path}"), %(href="#{privacy_path}"))
  end
end
