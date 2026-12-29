class User < ApplicationRecord
  authenticates_with_sorcery!
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  with_options if: -> { new_record? || changes[:crypted_password] } do
    validates :password, presence: true, length: { minimum: 8 }, confirmation: true
    validates :password_confirmation, presence: true
  end
  has_many :pays, dependent: :destroy # プリセットタイトルを先に削除するとpaysの参照エラーになるのでこの順番にする

  has_many :preset_titles, dependent: :destroy

  MAX_PRESET_TITLES = 20
  validates :preset_titles, length: { is: 3 }, on: :create
  validates :preset_titles, length: { maximum: MAX_PRESET_TITLES }, on: :update

  has_one :budget, dependent: :destroy

  accepts_nested_attributes_for :preset_titles
  accepts_nested_attributes_for :budget, reject_if: :all_blank


  # 指定した日の月の合計が、予算を超えているか（予算が未設定なら、false）
  def over_budget_in_month?(date = Date.current)
    return false if budget.nil?

    budget.over?(pays.in_month(date).sum(:amount))
  end

  # 課金登録画面で、最初に選んでおくタイトル（前回の課金で選んだもの。なければ、1つ目）
  def default_preset_title
    pays.order(created_at: :desc, id: :desc).first&.preset_title || preset_titles.order(:id).first
  end

  validate :preset_titles_must_be_unique,
    if: -> { preset_titles.any? { |t| t.new_record? || t.game_title_changed? } }

  private

  def preset_titles_must_be_unique
    titles = preset_titles.map(&:game_title).compact_blank
    errors.add(:preset_titles, :duplicated) if titles.uniq.size != titles.size
  end
end
