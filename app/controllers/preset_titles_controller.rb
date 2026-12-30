class PresetTitlesController < ApplicationController
  before_action :require_login
  before_action :set_user
  before_action :set_used_title_ids

  def edit
  end

  def update
    if @user.update(user_params)
      redirect_to mypage_path, notice: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  private
    # current_user とは別のオブジェクトにする（入力途中の値が、ヘッダーなどの表示に影響しないように）
    def set_user
      @user = User.find(current_user.id)
    end

  # 受け取るのは、既存のタイトルの id と game_title だけ。idのないもの（新しいタイトルの追加）は、無視する
  # 受け取るのは id と game_title だけ。追加欄のうち、何も入力されていないものは無視する
  def user_params
    permitted = params.require(:user).permit(preset_titles_attributes: %i[id game_title])
    titles = permitted[:preset_titles_attributes].to_h.reject do |_, title|
      title[:id].blank? && title[:game_title].blank?
    end
    { preset_titles_attributes: titles }
  end

  # 課金記録があるタイトルのidを、1回のSQLでまとめて取り出す
  def set_used_title_ids
    @used_title_ids = current_user.pays.distinct.pluck(:preset_title_id)
  end

  
end
