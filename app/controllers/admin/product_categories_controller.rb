class Admin::ProductCategoriesController < Admin::BaseController
  before_action :set_product_category, only: %i[edit update destroy]

  def index
    @product_categories = ProductCategory.ordered
  end

  def new
    @product_category = ProductCategory.new
  end

  def create
    @product_category = ProductCategory.new(product_category_params)

    if @product_category.save
      redirect_to admin_product_categories_path, notice: "카테고리를 등록했습니다."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @product_category.update(product_category_params)
      redirect_to admin_product_categories_path, notice: "카테고리를 수정했습니다."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @product_category.destroy
      redirect_to admin_product_categories_path, notice: "카테고리를 삭제했습니다.", status: :see_other
    else
      redirect_to admin_product_categories_path, alert: @product_category.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private
    def set_product_category
      @product_category = ProductCategory.find(params[:id])
    end

    def product_category_params
      params.expect(product_category: %i[name position])
    end
end
