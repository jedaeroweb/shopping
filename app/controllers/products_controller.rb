class ProductsController < ApplicationController
  allow_unauthenticated_access

  def index
    @product_categories = ProductCategory.ordered
    @products = Product.active.includes(:product_category).with_attached_image.order(id: :desc)

    if params[:product_category_id].present?
      @product_category = ProductCategory.find(params[:product_category_id])
      @products = @products.where(product_category: @product_category)
    end
  end

  def show
    @product = Product.active.find(params[:id])
    # 로그인 후 보던 상품으로 돌아오게 한다
    session[:return_to_after_authenticating] = product_url(@product) unless authenticated?
  end
end
