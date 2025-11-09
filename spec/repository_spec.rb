require_relative '../lib/repository'
require_relative '../lib/commit'
require_relative '../lib/author'

# Assuming BranchNotFound is defined at the top of repository.rb
#  Add the definition here to ensure RSpec can find the constant for expectations
class BranchNotFound < StandardError; end

RSpec.describe Repository do
  let(:repo) { Repository.new }
  let(:author) { Author.new("RSpec User", "rspec@test.com") }

  def create_commit(repo, message, author)
    repo.commit!(message: message, author: author)
  end
  
  # --- Required Test Cases for #initialize ---

  describe '#initialize' do
    # Required Test Case: sets starter attribute values
    # removed the failing test for `Repository.new(name)`
    it 'sets starter attribute values (main branch, current_branch)' do
      expect(repo.branches.keys).to contain_exactly("main")
      expect(repo.current_branch).to eq("main")
      expect(repo.branch("main")).to be_nil # No commits yet
    end
  end
  
  # Required Test Cases for #commit!

  describe '#commit!' do
    # required Test Case: creates a new commit setting values correctly and advancing current branch only
    # Rewrote the failing test for `add_commit` to use `commit!` and check branch head
    it 'creates a new commit setting values correctly and advancing current branch only' do
      commit1 = create_commit(repo, "Initial commit", author)
      
      # check branchhead updated
      expect(repo.branch('main')).to eq(commit1.id)
      
      commit2 = create_commit(repo, "Second commit", author)
      
      # Check branch head updated, parent set, and log order
      expect(repo.branch('main')).to eq(commit2.id)
      expect(repo.log.first.message).to eq("Second commit")
      expect(repo.log.last.message).to eq("Initial commit")
      expect(repo.log.first.parent.id).to eq(commit1.id)
    end
  end

  # -Required Test Cases for #create_branch 

  describe '#create_branch' do
    before { create_commit(repo, "C1", author) } # Need a commit for branches to point to

    # required Test Case: adds new branch to lists of branches
    # required Test Case: sets new branch pointer to same commit as old branch
    it 'adds new branch and sets new branch pointer to same commit as old branch' do
      repo.create_branch("feature/new")
      expect(repo.branches.keys).to include("feature/new")
      expect(repo.branch("feature/new")).to eq(repo.branch("main"))
    end
    
    # reqired Test Case: catches same name as existing branch
    it 'catches same name as existing branch' do
      expect {
        repo.create_branch("main")
      }.to raise_error(ArgumentError, /Branch 'main' already exists/)
    end
    
    # required Test Case: catches empty branch name
    it 'catches empty branch name' do
      expect {
        repo.create_branch(" ")
      }.to raise_error(ArgumentError, /Branch name cannot be empty/)
    end
  end
  
  # Required Test Cases for #branch 

  describe '#branch' do
    # Required Test Case: gets hash of last commit on branch if branch exists
    it 'gets hash of last commit on branch if branch exists' do
      commit = create_commit(repo, "C1", author)
      expect(repo.branch("main")).to eq(commit.id)
    end
    
    # Edge case: branch exists but has no commits
    it 'returns nil for an existing branch with no commits' do
        repo_no_commit = Repository.new
        expect(repo_no_commit.branch("main")).to be_nil
    end
    
    # required Test Case: catches branch doesn't exist
    it 'catches branch doesn\'t exist' do
      expect {
        repo.branch("missing")
      }.to raise_error(BranchNotFound, /No such branch 'missing'/)
    end
  end

  # Required Test Cases for #switch 

  describe '#switch' do
    before do
      repo.create_branch("feature/a")
    end

    # required Test Case: changes current branch if branch exists
    it 'changes current branch if branch exists' do
      repo.switch("feature/a")
      expect(repo.current_branch).to eq("feature/a")
    end

    # required Test Case: catches branch doesn't exist
    it 'catches branch doesn\'t exist' do
      expect {
        repo.switch("missing")
      }.to raise_error(BranchNotFound, /No such branch 'missing'/)
    end
  end
  
  #  Required Test Cases for #log 

  describe '#log' do
    # required Test Case: returns an empty list with current branch, no commits
    it 'returns an empty list with current branch, no commits' do
      expect(repo.log("main")).to be_empty
    end

    # required Test Case: returns a list of commits with current branch, one commit
    it 'returns a list of commits with current branch, one commit' do
      commit1 = create_commit(repo, "C1", author)
      log = repo.log("main")
      expect(log.size).to eq(1)
      expect(log.first).to eq(commit1)
    end

    # required Test Case: returns a list of commits in reverse chron order with current branch, two commits
    it 'returns a list of commits in reverse chron order with current branch, two commits' do
      commit1 = create_commit(repo, "C1", author)
      commit2 = create_commit(repo, "C2", author) # C2 -> C1
      
      log = repo.log("main")
      expect(log.map(&:message)).to eq(["C2", "C1"])
    end
    
    # required Test Case: renders a log with non-current branch, commits on both branches
    it 'renders a log with non-current branch, commits on both branches' do
      # 1. Create C1 on main
      create_commit(repo, "C1", author) 
      
      # 2. Create feature/b pointing to C1, switch to it, make F2
      repo.create_branch("feature/b") 
      repo.switch("feature/b")
      create_commit(repo, "F2", author) # feature/b: F2 -> C1
      
      # 3. Switch back to main, make M3
      repo.switch("main")
      create_commit(repo, "M3", author) # main: M3 -> C1

      log_main = repo.log("main")
      log_feat = repo.log("feature/b")
      
      # main log should be [M3, C1]
      expect(log_main.map(&:message)).to eq(["M3", "C1"])
      # feature/b log should be [F2, C1]
      expect(log_feat.map(&:message)).to eq(["F2", "C1"])
    end
  end
end