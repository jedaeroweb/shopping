require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "root lists only active products" do
    get root_url

    assert_response :success
    assert_select ".product-card", 2
    assert_select ".product-card", text: /판매중지/, count: 0
  end

  test "filters by category" do
    get products_url(product_category_id: product_categories(:electronics))

    assert_select ".product-card", 1
    assert_select ".product-card strong", "키보드"
  end

  test "shows a product" do
    get product_url(products(:shirt))

    assert_response :success
    assert_select "h1", "티셔츠"
    assert_select ".price", /19,900/
  end

  test "does not show an inactive product" do
    get product_url(products(:hidden))

    assert_response :not_found
  end
end
