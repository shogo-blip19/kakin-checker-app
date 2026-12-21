require "rails_helper"

RSpec.describe UserMailer, type: :mailer do
  describe "reset_password_email" do
    let(:user) { create(:user, email: "me@example.com") }
    let(:mail) { described_class.reset_password_email(user) }

    it "宛先と件名が正しいこと" do
      expect(mail.to).to eq [ "me@example.com" ]
      expect(mail.subject).to eq "【課金チェッカー】パスワード再設定のご案内"
    end

    it "送信元が設定されていること" do
      expect(mail.from).to be_present
    end

    it "本文が含まれること" do
      expect(mail.text_part.body.decoded).to include("パスワード再設定")
    end
  end
end
