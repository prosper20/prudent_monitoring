# Returns the deals (transactions) a user is permitted to see, applying the
# same scoping rules as DealPolicy::Scope. This is the single entry point the
# portals use to list transactions.
class TransactionsFor
  def self.call(user)
    new(user).call
  end

  def initialize(user)
    @user = user
  end

  def call
    DealPolicy::Scope.new(@user, Deal.includes(:investor, :investee)).resolve
                     .order(created_at: :desc)
  end
end
