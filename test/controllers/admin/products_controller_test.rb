require "test_helper"

class Admin::ProductsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "requires sign in" do
    sign_out
    get admin_root_url

    assert_redirected_to new_session_url
  end

  test "rejects non-admin users" do
    sign_in_as users(:one)
    get admin_products_url
    assert_redirected_to root_url

    assert_no_difference("Product.count") { delete admin_product_url(products(:shirt)) }
    assert_redirected_to root_url
  end

  test "lists inactive products too" do
    get admin_root_url

    assert_response :success
    assert_select "tbody tr", Product.count
    assert_select "td", "판매중지"
  end

  test "creates a product" do
    get new_admin_product_url
    assert_response :success

    assert_difference("Product.count", 1) do
      post admin_products_url, params: { product: {
        product_category_id: product_categories(:clothes).id, name: "양말", price: 3000, stock: 5, active: "1"
      } }
    end
    assert_redirected_to admin_products_url
  end

  test "shows errors for an invalid product" do
    assert_no_difference("Product.count") do
      post admin_products_url, params: { product: { name: "", price: -1 } }
    end

    assert_response :unprocessable_content
    assert_select "#error_explanation li"
  end

  test "updates a product" do
    get edit_admin_product_url(products(:shirt))
    assert_response :success

    patch admin_product_url(products(:shirt)), params: { product: { price: 15_000, active: "0" } }
    assert_redirected_to admin_products_url
    assert_equal 15_000, products(:shirt).reload.price
    assert_not products(:shirt).active?

    patch admin_product_url(products(:shirt)), params: { product: { price: -1 } }
    assert_response :unprocessable_content
  end

  test "destroys a product" do
    assert_difference("Product.count", -1) { delete admin_product_url(products(:shirt)) }
    assert_redirected_to admin_products_url
  end

  test "uploads, shows and removes an image" do
    product = products(:shirt)
    patch admin_product_url(product), params: { product: { image: fixture_file_upload("product.png", "image/png") } }
    assert product.reload.image.attached?

    get product_url(product)
    assert_select "img.product-image[alt='티셔츠']"
    get css_select("img.product-image").first["src"]
    follow_redirect!
    assert_response :success
    get edit_admin_product_url(product)
    assert_response :success

    patch admin_product_url(product), params: { product: { remove_image: "1" } }
    assert_not product.reload.image.attached?
  end

  test "rejects a file that is not an image" do
    file = Rack::Test::UploadedFile.new(StringIO.new("<html></html>"), "image/png", original_filename: "fake.html")
    patch admin_product_url(products(:shirt)), params: { product: { image: file } }

    assert_response :unprocessable_content
    assert_not products(:shirt).reload.image.attached?
  end

  test "does not overwrite stock that changed while editing" do
    product = products(:shirt)
    version = product.lock_version
    product.decrement!(:stock, 3)

    patch admin_product_url(product), params: { product: { stock: 10, lock_version: version } }
    assert_redirected_to edit_admin_product_url(product)
    assert_equal 7, product.reload.stock
  end
end
