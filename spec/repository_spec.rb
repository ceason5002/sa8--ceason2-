require_relative '../lib/repository'
require_relative '../lib/commit'
require_relative '../lib/author'

RSpec.describe Repository do
  describe "#initialize" do
    it "creates a repository with a name" do
      # arrange
      name = "TestRepo"

      # act
      repo = Repository.new(name)

      # assert
      expect(repo.name).to eq("TestRepo")
    end

    it "raises an error if name is empty" do
      # arrange
      name = ""

      # act & assert
      expect { Repository.new(name) }.to raise_error(ArgumentError)
    end
  end

  describe "#add_commit" do
    it "adds a commit to the repository" do
      # A/arrange
      repo = Repository.new("TestRepo")
      author = Author.new("Alice", "alice@example.com")
      commit = Commit.new("Initial commit", author)

      # act
      repo.add_commit(commit)

      # assert
      expect(repo.commits).to include(commit)
    end

    it "raises an error if commit is not a Commit object" do
      # arrange
      repo = Repository.new("TestRepo")
      bad_commit = "NotACommit"

      # act & asert
      expect { repo.add_commit(bad_commit) }.to raise_error(ArgumentError)
    end
  end
end
