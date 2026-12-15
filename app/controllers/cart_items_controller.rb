class CartItemsController < ApplicationController
  before_action :set_cart_item, only: %i[update destroy]

  def create
    attributes = params.expect(cart_item: %i[product_id quantity])
    product = Product.active.find(attributes[:product_id])
    cart_item = Current.user.cart_items.find_or_initialize_by(product: product)
    cart_item.quantity = cart_item.quantity.to_i + attributes[:quantity].to_i

    if cart_item.save
      redirect_to cart_path, notice: t(".added")
    else
      redirect_to product_path(product), alert: cart_item.errors.full_messages.to_sentence
    end
  end

  def update
    if @cart_item.update(params.expect(cart_item: [ :quantity ]))
      redirect_to cart_path, notice: t(".updated"), status: :see_other
    else
      redirect_to cart_path, alert: @cart_item.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def destroy
    @cart_item.destroy!
    redirect_to cart_path, notice: t(".removed"), status: :see_other
  end

  private
    def set_cart_item
      @cart_item = Current.user.cart_items.find(params[:id])
    end
end
