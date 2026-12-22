# 개발용 샘플 데이터입니다. 여러 번 실행해도 중복 생성되지 않습니다.
return unless Rails.env.development?

# 사진 출처와 라이선스는 db/seeds/images/CREDITS.md 참고
images_dir = Rails.root.join("db/seeds/images")

{
  "의류" => [
    [ "베이직 코튼 티셔츠", 19_900, 100, "부드러운 면 100% 기본 티셔츠입니다.", "cotton-tshirt.jpg" ],
    [ "데님 팬츠", 49_900, 40, "사계절 입기 좋은 스트레이트 핏 데님입니다.", "denim-pants.jpg" ],
    [ "울 니트", 69_000, 0, "가볍고 따뜻한 울 혼방 니트입니다.", "wool-knit.jpg" ]
  ],
  "전자기기" => [
    [ "무선 이어폰", 89_000, 30, "노이즈 캔슬링을 지원하는 무선 이어폰입니다.", "wireless-earbuds.jpg" ],
    [ "기계식 키보드", 129_000, 15, "적축 스위치를 사용한 텐키리스 키보드입니다.", "mechanical-keyboard.jpg" ]
  ],
  "생활용품" => [
    [ "스테인리스 텀블러", 24_000, 80, "보온과 보냉이 모두 되는 500ml 텀블러입니다.", "tumbler.jpg" ],
    [ "코튼 수건 5매 세트", 22_500, 60, "흡수력이 좋은 도톰한 수건 세트입니다.", "cotton-towels.jpg" ]
  ]
}.each.with_index(1) do |(category_name, products), position|
  category = ProductCategory.find_or_create_by!(name: category_name) { |c| c.position = position }

  products.each do |name, price, stock, description, image|
    product = category.products.find_or_create_by!(name: name) do |new_product|
      new_product.assign_attributes(price: price, stock: stock, description: description)
    end

    # 이미 올린 사진은 덮어쓰지 않는다
    next if product.image.attached?

    product.image.attach(io: images_dir.join(image).open, filename: image)
    raise ActiveRecord::RecordInvalid, product if product.errors.any?
  end
end
