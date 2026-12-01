require "rails_helper"

RSpec.describe ErrorMessagesHelper, type: :helper do
  describe "#public_error_messages" do
    it "すでに登録されているメールアドレスのエラーは、一般的な文言に置き換えること" do
      create(:user, email: "taken@example.com")
      user = build(:user, email: "taken@example.com")
      user.valid?

      messages = helper.public_error_messages(user)

      expect(messages).to eq([ I18n.t("shared.error_messages.try_again") ])
      expect(messages.join).not_to include("すでに存在")
    end

    it "メールアドレスの形式やパスワードなどのエラーは、そのまま表示すること" do
      user = build(:user, email: "invalid_email", password: "short", password_confirmation: "short")
      user.valid?

      expect(helper.public_error_messages(user)).to eq(user.errors.full_messages)
    end

    it "重複と、ほかのエラーが同時にあるとき、重複だけを置き換え、ほかは残すこと" do
      create(:user, email: "taken@example.com")
      user = build(:user, email: "taken@example.com", password: "short", password_confirmation: "short")
      user.valid?

      messages = helper.public_error_messages(user)

      expect(messages).to include(I18n.t("shared.error_messages.try_again"))
      expect(messages.join).not_to include("すでに存在")
      expect(messages.size).to eq(user.errors.size)
      expect(messages.size).to be >= 2
    end

    it "エラーがないときは、空の配列を返すこと" do
      user = build(:user)
      user.valid?

      expect(helper.public_error_messages(user)).to eq([])
    end
  end
end
