require_relative '../lib/commit'
require_relative '../lib/author'

RSpec.describe Commit do
  describe "#initialize" do
    it "creates a commit with a message and author" do
      # arrange
      author = Author.new("Alice", "alice@example.com")
      message = "Initial commit"

      # act
      commit = Commit.new(message, author)

      # Assert
      expect(commit.message).to eq("Initial commit")
      expect(commit.author).to eq(author)
    end

    it "raises an error if message is empty" do
      # arrange
      author = Author.new("Alice", "alice@example.com")
      message = ""

      # act & assert
      expect { Commit.new(message, author) }.to raise_error(ArgumentError)
    end

    it "raises an error if author is not an Author object" do
      # Arrange
      message = "Some commit"
      bad_author = "NotAnAuthor"

      # act & assert
      expect { Commit.new(message, bad_author) }.to raise_error(ArgumentError)
    end
  end
end
