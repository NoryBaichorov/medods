
required_tags = [ "отчетность", "операции", "звонок" ]

required_tags.each do |r_tag|
  Tag.find_or_create_by!(name: r_tag) do |tag|
    tag.required = true
  end
end

10.times do
  Tag.create!(name: Faker::Name.unique.name)
end
