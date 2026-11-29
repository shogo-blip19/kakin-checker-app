# ある月の、ユーザーの課金履歴（記録の一覧、合計、予算）をまとめて扱う
class MonthlyHistory
  attr_reader :user, :month

  # "2025-10" のような文字列を、その月の1日にする。不正な値なら、今月にする
  def self.parse_month(value)
    Date.strptime(value.to_s, "%Y-%m")
  rescue Date::Error
    Date.current.beginning_of_month
  end

  def initialize(user, month)
    @user = user
    @month = month
  end

  # その月の記録（新しい順）。一覧でゲームタイトルを表示するため、まとめて読み込む
  def pays
    @pays ||= month_pays.recent_first.includes(:preset_title)
  end

  def total
    @total ||= month_pays.sum(:amount)
  end

  def budget
    user.budget
  end

  private
    def month_pays
      user.pays.in_month(month)
    end
end
