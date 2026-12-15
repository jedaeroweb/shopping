class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: %i[edit update destroy]

  def index
    @products = Product.includes(:product_category).with_attached_image.order(id: :desc)
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)

    if @product.save
      redirect_to admin_products_path, notice: "상품을 등록했습니다."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to admin_products_path, notice: "상품을 수정했습니다."
    else
      render :edit, status: :unprocessable_content
    end
  rescue ActiveRecord::StaleObjectError
    # 수정하는 동안 주문으로 재고가 바뀌었다면 옛 재고로 덮어쓰지 않는다
    redirect_to edit_admin_product_path(@product), alert: "수정하는 동안 재고나 상품 정보가 바뀌어 저장하지 않았습니다. 확인 후 다시 수정해 주세요."
  end

  def destroy
    @product.destroy!
    redirect_to admin_products_path, notice: "상품을 삭제했습니다.", status: :see_other
  end

  private
    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.expect(product: %i[product_category_id name description price stock active image remove_image lock_version])
    end
end
