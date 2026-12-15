class Admin::OrdersController < Admin::BaseController
  before_action :set_order, only: %i[show update]

  def index
    @orders = Order.includes(:user).order(id: :desc)
  end

  def show
  end

  def update
    if @order.transition_to(params.expect(order: [ :status ])[:status])
      redirect_to admin_order_path(@order), notice: "주문 상태를 변경했습니다.", status: :see_other
    else
      redirect_to admin_order_path(@order), alert: "변경할 수 없는 상태입니다.", status: :see_other
    end
  end

  private
    def set_order
      @order = Order.find(params[:id])
    end
end
