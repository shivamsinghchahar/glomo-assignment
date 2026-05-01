require "rails_helper"

RSpec.describe User, type: :model do
  describe ".new" do
    it "creates a valid user" do
      user = User.new(email: "test@example.com", pin: "1234")
      expect(user).to be_valid
    end
  end
end
