class PaysController < ApplicationController
  before_action :require_login
  before_action :set_pay, only: %i[edit update destroy]
  before_action :set_over_budget, only: %i[new create]

  def index
    history = MonthlyHistory.new(current_user, MonthlyHistory.parse_month(params[:month]))
    @month = history.month
    @pays = history.pays
    @total = history.total
    @budget = history.budget
  end


  def new
    @pay = current_user.pays.build(paid_at: Date.current, preset_title: current_user.default_preset_title)
  end


  def create
    @pay = current_user.pays.build(pay_params)

    if @pay.save
      redirect_to home_path, notice: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @pay.update(pay_params)
      redirect_to month_list_path(@pay), notice: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @pay.destroy
    redirect_to month_list_path(@pay), notice: t(".success"), status: :see_other
  end

  private
    def set_pay
      @pay = current_user.pays.find(params[:id])
    end

    def pay_params
      params.require(:pay).permit(:preset_title_id, :amount, :paid_at)
    end



    # その記録の日付の月の、履歴一覧のパス
    def month_list_path(pay)
      pays_path(month: pay.paid_at.strftime("%Y-%m"))
    end

    # 今月の合計が、予算を超えているか（課金登録画面の案内に使う）
    def set_over_budget
      @over_budget = current_user.over_budget_in_month?
    end
end
