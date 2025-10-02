require_relative '../lib/author'

RSpec.describe Author do
  describe "#initialize" do
    it "creates an author with valid name and email" do
      # arange
      name = "Alice"
      email = "alice@example.com"

      # act
      author = Author.new(name, email)

      # assert
      expect(author.name).to eq("Alice")
      expect(author.email).to eq("alice@example.com")
    end

    it "raises an error if name is empty" do
      # arrange
      name = ""
      email = "alice@example.com"

      # act & assert
      expect { Author.new(name, email) }.to raise_error(ArgumentError)
    end

    it "raises an error if email is empty" do
      # arrange
      name = "Alice"
      email = ""

      # Act & Assert
      expect { Author.new(name, email) }.to raise_error(ArgumentError)
    end

    it "raises an error if email is invalid" do
      # arrange
      name = "Alice"
      email = "not-an-email"

      # act & assert
      expect { Author.new(name, email) }.to raise_error(ArgumentError)
    end
  end
end
