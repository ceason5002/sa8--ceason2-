require_relative '../lib/author'

RSpec.describe Author do
  describe "#initialize" do
    it "creates an author with valid name and email" do
      author = Author.new("Alice", "alice@example.com")
      expect(author.name).to eq("Alice")
      expect(author.email).to eq("alice@example.com")
    end

    it "raises an error if name is empty" do
      expect { Author.new("", "alice@example.com") }.to raise_error(ArgumentError)
    end

    it "raises an error if email is empty" do
      expect { Author.new("Alice", "") }.to raise_error(ArgumentError)
    end

    it "raises an error if email is invalid" do
      expect { Author.new("Alice", "not-an-email") }.to raise_error(ArgumentError)
    end
  end
end
