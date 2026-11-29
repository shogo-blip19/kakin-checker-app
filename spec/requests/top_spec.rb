require "rails_helper"

RSpec.describe "Top", type: :request do
  describe "GET /" do
    it "正常に表示される" do
      get "/"
      expect(response).to have_http_status(:success)
    end

    it "「アプリを始める」ボタンが表示される" do
      get "/"
      expect(response.body).to include("アプリを始める")
    end
  end

  describe "GET /（説明の内容）" do
    it "アプリの概要（4つの特徴）が表示されること" do
      get root_path

      expect(response.body).to include(
        "このアプリについて",
        "3タップで記録",
        "合計は、見たいときだけ",
        "「円」ではなく「課金力」",
        "予算は、やさしくお知らせ"
      )
    end

    it "使い方（3つのステップ）が、順番に表示されること" do
      get root_path

      body = response.body
      expect(body).to include("使い方", "会員登録", "課金したら、3タップで記録", "振り返りたいときに、月を選ぶ")
      expect(body.index("会員登録")).to be < body.index("課金したら、3タップで記録")
      expect(body.index("課金したら、3タップで記録")).to be < body.index("振り返りたいときに、月を選ぶ")
    end

    it "3タップの流れ（タイトル、金額、登録）が表示されること" do
      get root_path

      expect(response.body).to include("① タイトルを選ぶ", "② 金額を選ぶ", "③ 登録")
    end

    it "見出し（h1）に、キャッチコピーが表示されること" do
      get root_path

      expect(response.body).to match(%r{<h1[^>]*>[^<]*ガチャ結果に、後悔を残さない。})
    end
  end

  describe "GET /（ログイン前後の切り替え）" do
    it "未ログインのとき、アプリを始めるは新規登録へ、ログインへのリンクもあること" do
      get root_path

      expect(response.body).to include("アプリを始める")
      expect(response.body).to include(%(href="#{new_user_path}"))
      expect(response.body).to include(%(href="#{login_path}"))
    end

    it "ログイン済みのとき、ホームへのボタンが表示され、アプリを始めるは表示されないこと" do
      log_in_as(create(:user))

      get root_path

      expect(response.body).to include("ホームへ")
      expect(response.body).not_to include("アプリを始める")
    end
  end
end
