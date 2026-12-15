# 개발용 샘플 데이터입니다. 여러 번 실행해도 중복 생성되지 않습니다.
return unless Rails.env.development?

{
  "의류" => [
    [ "베이직 코튼 티셔츠", 19_900, 100, "부드러운 면 100% 기본 티셔츠입니다." ],
    [ "데님 팬츠", 49_900, 40, "사계절 입기 좋은 스트레이트 핏 데님입니다." ],
    [ "울 니트", 69_000, 0, "가볍고 따뜻한 울 혼방 니트입니다." ]
  ],
  "전자기기" => [
    [ "무선 이어폰", 89_000, 30, "노이즈 캔슬링을 지원하는 무선 이어폰입니다." ],
    [ "기계식 키보드", 129_000, 15, "적축 스위치를 사용한 텐키리스 키보드입니다." ]
  ],
  "생활용품" => [
    [ "스테인리스 텀블러", 24_000, 80, "보온과 보냉이 모두 되는 500ml 텀블러입니다." ],
    [ "코튼 수건 5매 세트", 22_500, 60, "흡수력이 좋은 도톰한 수건 세트입니다." ]
  ]
}.each.with_index(1) do |(category_name, products), position|
  category = ProductCategory.find_or_create_by!(name: category_name) { |c| c.position = position }

  products.each do |name, price, stock, description|
    category.products.find_or_create_by!(name: name) do |product|
      product.assign_attributes(price: price, stock: stock, description: description)
    end
  end
end
