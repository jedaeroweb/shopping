class OrdersController < ApplicationController
  before_action :set_order, only: %i[show cancel]

  def index
    @orders = Current.user.orders.includes(:order_items).order(id: :desc)
  end

  def show
  end

  def new
    load_cart
    return redirect_to(cart_path) if @cart_items.empty? || !@cart_items.all?(&:orderable?)

    @order = Order.new(recipient_name: Current.user.name)
  end

  def create
    @order = Order.new(order_params.merge(user: Current.user))

    if @order.place_from_cart(expected_total: params[:expected_total].to_i)
      redirect_to @order, notice: t(".placed")
    else
      load_cart
      render :new, status: :unprocessable_content
    end
  end

  def cancel
    if @order.cancel_by_customer
      redirect_to @order, notice: t(".canceled"), status: :see_other
    else
      redirect_to @order, alert: t(".not_cancelable"), status: :see_other
    end
  end

  private
    def set_order
      @order = Current.user.orders.find(params[:id])
    end

    def load_cart
      @cart_items = Current.user.cart_items.includes(:product).order(:id).load
      @total = @cart_items.sum(&:subtotal)
    end

    def order_params
      params.expect(order: %i[recipient_name phone postal_code address])
    end
end
