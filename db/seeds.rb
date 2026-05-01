User.find_or_create_by!(email: "alice@example.com") do |user|
  user.pin = "1234"
  user.balance = 1000.00
end

User.find_or_create_by!(email: "bob@example.com") do |user|
  user.pin = "5678"
  user.balance = 500.00
end
