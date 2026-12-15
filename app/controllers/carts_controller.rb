class CartsController < ApplicationController
  def show
    @cart_items = Current.user.cart_items.includes(product: { image_attachment: :blob }).order(:id)
  end
end
