require "rails_helper"

RSpec.describe MonthlyHistory, type: :model do
  let(:user) { create(:user) }
  let(:month) { Date.new(2025, 10, 1) }
  let(:history) { described_class.new(user, month) }

  def add_pay(amount, paid_at:, owner: user)
    create(:pay, user: owner, preset_title: owner.preset_titles.order(:id).first, amount: amount, paid_at: paid_at)
  end

  describe ".parse_month" do
    it "「年-月」の文字列を、その月の1日にすること" do
      expect(described_class.parse_month("2025-10")).to eq(Date.new(2025, 10, 1))
    end

    [ "abc", "2025-13", "", nil ].each do |invalid|
      it "不正な値（#{invalid.inspect}）なら、今月の1日にすること" do
        expect(described_class.parse_month(invalid)).to eq(Date.current.beginning_of_month)
      end
    end
  end

  describe "#pays" do
    it "その月の、そのユーザーの記録だけを、新しい日付順に返すこと" do
      newer = add_pay(1_000, paid_at: Date.new(2025, 10, 15))
      older = add_pay(2_000, paid_at: Date.new(2025, 10, 1))
      add_pay(3_000, paid_at: Date.new(2025, 9, 30))
      add_pay(4_000, paid_at: Date.new(2025, 10, 10), owner: create(:user))

      expect(history.pays.to_a).to eq([ newer, older ])
    end

    it "ゲームタイトルを、まとめて読み込んでいること（N+1を避ける）" do
      add_pay(1_000, paid_at: Date.new(2025, 10, 15))

      expect(history.pays.first.association(:preset_title)).to be_loaded
    end
  end

  describe "#total" do
    it "その月の、そのユーザーの記録の合計を返すこと" do
      add_pay(1_000, paid_at: Date.new(2025, 10, 15))
      add_pay(2_000, paid_at: Date.new(2025, 10, 1))
      add_pay(99_999, paid_at: Date.new(2025, 9, 30))
      add_pay(88_888, paid_at: Date.new(2025, 10, 10), owner: create(:user))

      expect(history.total).to eq(3_000)
    end

    it "記録がなければ、0を返すこと" do
      expect(history.total).to eq(0)
    end
  end

  describe "#budget" do
    it "ユーザーの予算を返すこと" do
      budget = create(:budget, user: user, amount: 50_000)

      expect(history.budget).to eq(budget)
    end

    it "予算が未設定なら、nilを返すこと" do
      expect(history.budget).to be_nil
    end
  end
end
