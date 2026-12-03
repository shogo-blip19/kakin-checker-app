class MypagesController < ApplicationController
  before_action :require_login

  def show
    @preset_titles = current_user.preset_titles.order(:id)
    @budget = current_user.budget
  end
end
